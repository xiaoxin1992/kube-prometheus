# kube-prometheus
根据kube-prometheus，自定义了prometheus的组建

### 构建环境需要
1. jsonnnet
安装文档参考: https://github.com/google/jsonnet
2. jb
安装文档参考: https://github.com/jsonnet-bundler/jsonnet-bundler
3. gojsontoyaml需要go环境
```
go install github.com/brancz/gojsontoyaml@latest
```
### 重新生成执行
```shell
./build.sh
```

### 部署使用
```shell
# Create the namespace and CRDs, and then wait for them to be available before creating the remaining resources
# Note that due to some CRD size we are using kubectl server-side apply feature which is generally available since kubernetes 1.22.
# If you are using previous kubernetes versions this feature may not be available and you would need to use kubectl create instead.
kubectl apply --server-side -f manifests/setup
kubectl wait \
    --for condition=Established \
    --all CustomResourceDefinition \
    --namespace=monitoring
kubectl apply -f manifests/
```

### 移除
```shell
kubectl delete --ignore-not-found=true -f manifests/ -f manifests/setup
```


### Agent部署使用
```shell
# Create the namespace and CRDs, and then wait for them to be available before creating the remaining resources
# Note that due to some CRD size we are using kubectl server-side apply feature which is generally available since kubernetes 1.22.
# If you are using previous kubernetes versions this feature may not be available and you would need to use kubectl create instead.
kubectl apply --server-side -f manifests-agent/setup
kubectl wait \
    --for condition=Established \
    --all CustomResourceDefinition \
    --namespace=monitoring
kubectl apply -f manifests-agent/
```

### 移除
```shell
kubectl delete --ignore-not-found=true -f manifests-agent/ -f manifests-agent/setup
```
### 服务端的prometheus需要加参数
```shell
./prometheus  --web.enable-remote-write-receiver --storage.tsdb.retention.time=15d
```

### 如果要使用私有仓库可以使用下面命令生成
将输出的镜像转存到私有的仓库中
```
jb update
jsonnet -J vendor -S --tla-str repository=harbor.test.com/base sync-to-internal-registry.jsonnet
```
重新生成
```
REPOSITORY=harbor.test.com/base ./build.sh
```
重新生成agent(可选)
```
REPOSITORY=harbor.test.com/base ./build-agent.sh
```

