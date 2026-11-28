# dependencies
```
brew install qt      
brew install cli11   
brew install cpptrace
brew install polkit  
brew install jemalloc
brew install vulkan-headers
```

* not sure if needed
```
sudo apt install libpam0g-dev         
sudo apt install libpolkit-agent-1-0  
sudo apt install libpolkit-agent-1-dev
```

# configure
```
cmake -S . -B build -GNinja \
  -DCMAKE_BUILD_TYPE=Release \
  -DVENDOR_CPPTRACE=ON \
  -DCMAKE_EXE_LINKER_FLAGS="-L$(brew --prefix)/lib -Wl,-rpath,$(brew --prefix)/lib"
```

`cmake --build build --parallel`

# build
`cmake --build build --parallel`

# executable location
`/home/mikhail/tools/quickshell/build/src/quickshell`

# symlinks creations

```
cd ~
mkdir -p ~/.local/bin/
cd ~/.local/bin/
ln -s ~/tools/quickshell/build/src/quickshell quickshell
ln -s ~/tools/quickshell/build/src/quickshell qs
```
