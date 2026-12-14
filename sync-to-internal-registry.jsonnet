local l = import 'kube-prometheus/addons/config-mixins.libsonnet';
local kp = import 'kube-prometheus/main.libsonnet';
local versions = import 'versions.json';
local config = kp.values.common;

local makeImages(config) = [
  {
    name: config.images[image],
    version: versions[image],
  }
  for image in std.objectFields(config.images)
  if std.objectHas(versions, image)
];

local upstreamImage(image) ='%s:v%s' % [std.split(image.name, ':')[0], image.version];
local downstreamImage(registry, image) = '%s/%s' % [registry, l.imageName('%s:v%s' % [std.split(image.name, ':')[0], image.version])];

local pullPush(image, newRegistry) = [
  'docker pull %s' % upstreamImage(image),
  'docker tag %s %s' % [upstreamImage(image), downstreamImage(newRegistry, image)],
  'docker push %s' % downstreamImage(newRegistry, image),
];

local images = makeImages(config);

local output(repository) = std.flattenArrays([
  pullPush(image, repository)
  for image in images
]);

function(repository='my-registry.com/repository')
    std.join('\n', output(repository))