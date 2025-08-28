# example_dot_env

Makes example.env versions of all .env files in the current directory (and subdirectories)

Run using: 
```sh
docker run -it --mount type=bind,src=.,dst=/app/data git.nuv.sh/nuv/example_dot_env:latest
```
Creates  
example.env
```sh
SOME_VARIABLE=
```
from  
.env
```.sh
SOME_VARIABLE=some_secret_key
```
