<x-mail::message>
# You're registered, {{ $learnerName }}!

Your place in **{{ $courseTitle }}** is confirmed. Your course lessons are ready whenever you are.

<x-mail::button :url="$courseUrl">
Start learning
</x-mail::button>

Happy learning,<br>
StudyCourse
</x-mail::message>
