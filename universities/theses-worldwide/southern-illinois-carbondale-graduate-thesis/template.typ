#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 let m(k,d:"")={let a=meta.at(k,default:d);if a in ("",none){d}else{a}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd{"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let name-list=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=name-list.join(", ")
 let major=m("major")
 let school=m("school")
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last())
 let defense=m("defense-date")
 let approved=m("approval-date",d:defense)
 let chair=if blind{""}else{m("chair")}
 let professor=if blind{""}else{m("major-professor",d:chair)}
 let committee=if blind{()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let prior=if blind{()}else{m("prior-degrees").split(regex("\\s*\\n\\s*")).filter(a=>a!="")}
 let flip()=pagebreak(weak:true)
 let phase=state("siuc-roman",true)
 let letterw=468pt
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:name-list,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 let head(c,listed:true)=heading(c,level:1,outlined:listed,numbering:none)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let stack-lines(a,lo:1.8pt,al:center)=block(width:100%,above:0pt,below:0pt,breakable:false,align(al,{
   set par(first-line-indent:0pt,leading:lo,spacing:lo,justify:false)
   a.join(linebreak())
 }))
 let place-groups(parts)=context{
   let total=parts.map(a=>measure(a.last(),width:letterw).height).sum()
   let slack=parts.map(a=>a.first()).sum()
   let scale=calc.min(1,calc.max(0,(642pt-total)/slack))
   for (gap,b) in parts{if gap>0pt{v(gap*scale,weak:false)};b}
 }
 let inst=[Southern Illinois University Carbondale]
 place-groups(((0pt,stack-lines((upper(title),))),
   (112.2pt,stack-lines(([by],author),lo:15.6pt)),
   (15.6pt,stack-lines(if prior.len()==0{("",)}else{prior})),
   (if phd{153.6pt}else{139.8pt},stack-lines(([A #noun],[Submitted in Partial Fulfillment of the Requirements for the],[#degree Degree]))),
   (181.2pt,stack-lines((school,[in the Graduate School],inst,date)))))
 flip()
 if m("copyright",d:false) and not blind and author not in (none, ""){
   v(if phd{268.6pt}else{280.6pt},weak:false)
   stack-lines(([Copyright by #author, #year],[All Rights Reserved]))
   flip()
 }
 let att=([A #noun Submitted in Partial],[Fulfillment of the Requirements],[for the Degree of],degree,if major!=""{[in the field of #major]}else{[]})
 let members=(if chair!=""{([#chair, Chair],)}else{()})+committee
 let approval-bottom = if members.len()>0{calc.max(12pt,84.6pt - 27.6pt*(members.len() - 3))}else{84.6pt}
 place-groups(((0pt,stack-lines(([#upper(noun) APPROVAL],))),(43.2pt,stack-lines((upper(title),))),
   (70.8pt,stack-lines(([by],author),lo:15.6pt)),
   (43.2pt,stack-lines(att,lo:15.6pt)),
   (43.2pt,stack-lines(([Approved by:],..members),lo:15.6pt)),
   (approval-bottom,stack-lines(([Graduate School],inst,approved)))))
 let footer(fmt)=context align(center,move(dy:4pt,box(counter(page).display(fmt))))
 set page(numbering:"i",footer:footer("i"),footer-descent:18pt)
 counter(page).update(1)
 let minor-title(t)=grid(columns:(40.5pt,1fr),align:left+top,single([TITLE:]),single(upper(t)))
 let abs-title=[AN ABSTRACT OF THE #upper(noun) OF]
 head(abs-title)
 block(width:100%,above:0pt,below:0pt,single([
   #if author not in (none, "") [#author, ]for the #degree degree#if major!="" [ in #major], presented#if defense!="" [ on #defense], at #inst.
 ]))
 v(15.6pt,weak:false)
 block(width:100%,above:0pt,below:0pt,minor-title(title))

 v(15.6pt,weak:false)
 block(width:100%,above:0pt,below:0pt,single([MAJOR PROFESSOR: #professor]))
 v(15.6pt,weak:false)
 if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 keyword-note
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGMENTS]);s("acknowledgements")}
 for (k,h) in (("dedication",[DEDICATION]),("preface",[PREFACE])){
   if not blind and m(k)!=""{flip();head(h);m(k)}
 }
 let row(c,l,inset:0pt)=context{
   let n=numbering(if phase.at(l){"i"}else{"1"},counter(page).at(l).first())
   block(width:100%,above:0pt,below:15.6pt,breakable:false,{
     grid(columns:(1fr,28pt),column-gutter:3pt,align:(left+top,right+bottom),
       block(inset:(left:inset),above:0pt,below:0pt,single(link(l,[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ]))),
       single(link(l,n)))
   })
 }
 let cols(label)=block(width:100%,above:0pt,below:15.6pt,grid(columns:(1fr,28pt),align:(left,right),single(label),single([PAGE])))
 flip();head([TABLE OF CONTENTS],listed:false);cols([CHAPTER])
 context{
   let hds=query(heading.where(level:1,outlined:true)).map(h=>(h.location(),if h.body==abs-title{[ABSTRACT]}else{h.body},""))
   let cc=query(<siuc-toc-chapter>).map(x=>(x.location(),x.value,"CHAPTERS"))
   let ap=query(<siuc-toc-appendix>).map(x=>(x.location(),x.value,"APPENDICES"))
   let order=(hds+cc+ap).sorted(key:x=>(x.first().page(),x.first().position().y))
   let cur=""
   for (l,b,key) in order{
     if key!="" and key!=cur{block(width:100%,above:0pt,below:15.6pt,single(key))}
     cur=key
     row(b,l,inset:if key==""{0pt}else{36pt})
   }
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[TABLE]),(image,[LIST OF FIGURES],[FIGURE])){
     let figs=query(figure.where(kind:k)).filter(x=>x.outlined and x.caption!=none)
     if figs.len()>0{
       flip();head(h);cols(tag)
       for f in figs{
         let tn=if f.numbering==none{[]}else{[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) – ]}
         row([#tn#f.caption.body],f.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:footer("1"))
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:8pt)
 set figure.caption(separator:[ – ])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,single(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   set block(above:27.6pt,below:27.6pt,breakable:measure(f.body,width:letterw).height+44pt>648pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 let section(tag,c)={
   counter(figure.where(kind:table)).update(0)
   counter(figure.where(kind:image)).update(0)
   counter(math.equation).update(0)
   let fmt(..n)=tag+"."+str(n.pos().last())
   let eq(..n)="("+tag+"."+str(n.pos().last())+")"
   set figure(numbering:fmt)
   set math.equation(supplement:[Equation],numbering:eq)
   c
 }
 let splits(c,appendix:false)={
   let a=()
   let anchor=none
   let o=()
   let h=none
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let last=a.enumerate().filter(((i,p))=>p not in ([],[ ]) and p.func()!=parbreak).map(p=>p.first()).last(default:none)
       let carry=if last!=none and a.at(last).func()==(context []).func(){a.at(last)}else{none}
       if carry!=none{let removed=a.remove(last)}
       let pre=if appendix and h==none and o.len()==0{a}else{()}
       if h!=none or (not appendix and a.any(q=>q.func()!=parbreak and q not in ([],[ ]))){o.push((h,a,anchor))}
       h=e;a=pre;anchor=carry
     }else{a.push(e)}
   }
   if h!=none or a.any(q=>q.func()!=parbreak and q not in ([],[ ])){o.push((h,a,anchor))}
   o
 }
 for (i,(h,c,binding)) in splits(s("body")).enumerate(){
   if i>0{flip()}
   binding
   if h!=none{
     let printed=heading([CHAPTER #str(i+1) #linebreak()#h.body],level:1,outlined:false,numbering:none)
     [#metadata([CHAPTER #str(i+1) – #h.body]) <siuc-toc-chapter>]
     tagged-h(h,printed)
   }
   section(str(i+1),c.join())
 }
 if has("exhibits"){flip();head([EXHIBITS]);s("exhibits")}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,c,binding)) in splits(s("appendix"),appendix:true).enumerate(){
     flip()
     binding
     let letter=numbering("A",i+1)
     [#metadata(if h==none{[APPENDIX #letter]}else{[APPENDIX #letter – #h.body]}) <siuc-toc-appendix>]
     tagged-h(h,heading(if h==none{[APPENDIX #letter]}else{[APPENDIX #letter #linebreak()#upper(h.body)]},level:1,outlined:false,numbering:none))
     section(letter,c.join())
   }
 }
 flip();head([VITA])
 stack-lines(([Graduate School],inst))
 v(15.6pt,weak:false)
 let units=if blind{()}else{m("vita-education").split(regex("\\s*\\n\\s*")).filter(a=>a!="")}
 if not blind and author not in (none, ""){
   stack-lines((author,..if m("vita-email")!=""{(m("vita-email"),)}else{()}),al:left)
   v(15.6pt,weak:false)
 }
 if units.len()>0{
   stack-lines(units,al:left)
   v(15.6pt,weak:false)
 }
 if not blind and m("vita-awards")!=""{
   stack-lines(([Special Honors and Awards:],m("vita-awards")),al:left)
   v(15.6pt,weak:false)
 }
 stack-lines(([#noun Paper Title:],title),al:left)
 if professor!=""{v(15.6pt,weak:false);stack-lines(([Major Professor: #professor],),al:left)}
 if not blind and m("vita-publications")!=""{
   v(15.6pt,weak:false);stack-lines(([Publications:],m("vita-publications")),al:left)
 }
}
