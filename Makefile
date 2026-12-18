all: README.md .doctoc-stamp .link-check-stamp

README.md: .profile.ps1-include-stamp .nanosetup.ps1-include-stamp \
	.install.ps1-include-stamp .install-user.ps1-include-stamp \
	.ports-task.ps1-include-stamp .build-task.ps1-include-stamp \
	.choco-install.ps1-include-stamp ..vimrc-include-stamp \
	.make-busybox.cmd-include-stamp .make-git-bash.cmd-include-stamp \
	..shrc-include-stamp ..tmux-pwsh.conf-include-stamp \
	.install-msys2.ps1-include-stamp ..bashrc-include-stamp \
	.install-msys2-buildenv.ps1-include-stamp .make-msys2.cmd-include-stamp \
	.fix-ssh-perms.ps1-include-stamp \
	.ports-task-password.ps1-include-stamp \
	.compress-installation.ps1-include-stamp \
	.compression-task.ps1-include-stamp \
	.restore-boot-order.ps1-include-stamp \
	.boot-order-task.ps1-include-stamp \
	.restore-boot-order.service-include-stamp \
	.tmux.service-include-stamp \
	..wslconfig-include-stamp

.%-include-stamp: %
	@echo Inserting updated $<
	@# Strip CRs from the source, rewriting it only if it had any.
	@tr -d '\r' < $< > $<.new; cmp -s $< $<.new || cp $<.new $<; rm $<.new
	@awk -v include_file=$< -f insert-file.awk ./README.md > ./README.md.new
	@cp README.md.new README.md
	@rm README.md.new
	@touch $@

.doctoc-stamp: README.md
	@doctoc --notitle --github README.md
	@touch .doctoc-stamp

ifneq (,$(findstring Windows,$(OS)))
    NPM=npm.cmd
else
    NPM=npm
endif

# 403 means the site refused the checker, not that the link is broken, which
# github.com and learn.microsoft.com both do. The list replaces the defaults
# rather than adding to them, so 200 and 206 have to be repeated here.
.link-check-stamp: README.md
	@markdown-link-check -q -a 200,206,403 README.md
	@touch .link-check-stamp

.PHONY: clean test

test:
	@pwsh -noprofile -command 'invoke-pester ./profile.tests.ps1 -output detailed'

clean:
	@rm .*-stamp
