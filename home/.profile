# Tracked by mise (mise dot status); edits are saved and synced to GitHub automatically.
# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.
# see /usr/share/doc/bash/examples/startup-files for examples.
# the files are located in the bash-doc package.

# the default umask is set in /etc/profile; for setting the umask
# for ssh logins, install and configure the libpam-umask package.
#umask 022

# if running bash
if [ -n "$BASH_VERSION" ]; then
    # include .bashrc if it exists
    if [ -f "$HOME/.bashrc" ]; then
	. "$HOME/.bashrc"
    fi
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/bin" ] ; then
    PATH="$HOME/bin:$PATH"
fi

# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi

# mise: JDK + tool shims for every login shell, including non-interactive ones.
# `mise activate` in .bashrc only covers interactive bash; shims work everywhere.
# Ask mise for the current JDK rather than hardcoding a version, so this keeps
# working after `mise use -g java@<other>`. Costs ~30ms at shell start.
if command -v mise >/dev/null 2>&1; then
    _mise_java="$(mise where java 2>/dev/null)"
    [ -n "$_mise_java" ] && export JAVA_HOME="$_mise_java"
    unset _mise_java
fi

# Shims resolve the right version per directory; guard against double-sourcing.
case ":$PATH:" in
    *":$HOME/.local/share/mise/shims:"*) ;;
    *) export PATH="$HOME/.local/share/mise/shims:$PATH" ;;
esac
