# Bash reads this file for login shells INSTEAD of ~/.profile, and does not read
# ~/.bashrc either - so pull both in explicitly or login shells lose mise, JAVA_HOME
# and the ssh-agent setup.
[ -f ~/.profile ] && . ~/.profile
[ -f ~/.bashrc ]  && . ~/.bashrc

export PATH=~/bin:$PATH
eval "$(oh-my-posh init bash --config $HOME/.config/oh-my-posh/clean-detailed.omp.json)"
