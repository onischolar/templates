#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let credential=m("prior-degree")
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=names.join(", ")
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let advisors=if blind{()}else{split(m("major-professor"))}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("program")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(" ")
 let prelim=true
 let phase=state("unt-roman",true)
 let flip()=pagebreak(weak:true)
 let gap=15.6pt

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ETD submission metadata when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:if m("paper",d:"letter")=="a4"{"a4"}else{"us-letter"},margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:gap,spacing:gap)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4)):set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:4)):set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set text(weight:"bold")
 show heading.where(level:4):set text(weight:"bold",style:"italic")
 let terminal(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:5):h=>strong(terminal(h.body)) + [ ]
 show heading.where(level:6):h=>strong(emph(terminal(h.body))) + [ ]
 let head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed),target:target)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[University of North Texas]
 let cap-width=if m("paper")=="a4"{451.28pt}else{468pt}
 context{
   let members=advisors.map(n=>[#n, Major Professor])+members.map(n=>[#n, Committee Member])
   let others=if blind{()}else{
     (("department-chair","Department Chair"),("dean","Dean of the College"),("vp-research","Vice President for Research and Innovation")).filter(p=>m(p.first())!="").map(p=>[#m(p.first()), #p.last()])
   }
   let admin=if blind{()}else{split(m("administration"))}
   let approved=members+admin+others
   let title-lines=upper(title).split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
   let blocks=(
     (0pt,lines(title-lines+([#author#if credential!="" and not blind{[, #credential]}],),leading:15.6pt)),
     (98.4pt,lines(([#(if phd{"Dissertation"}else{"Thesis"}) Prepared for the Degree of],upper(degree)),leading:15.6pt)),
     (98.4pt,lines((upper(inst),date),leading:15.6pt)),
     (98.4pt,if approved.len()>0{
       block(width:100%,above:0pt,below:0pt,{lines(([APPROVED:],),align-to:left);v(15.6pt,weak:false);lines(approved,align-to:left)})
     }else{[]}),
   ).filter(p=>p.last()!=[])
   let h=blocks.map(p=>measure(p.last(),width:cap-width).height).sum()
   let g=blocks.map(p=>p.first()).sum()
   let ratio=calc.max(0,calc.min(1,(642pt-h)/g))
   for (g,c) in blocks{if g>0pt{v(g*ratio,weak:false)};c}
 }
 flip()
 let front(f)=context{
   let start=query(if f=="i"{<unt-front>}else{<unt-body>}).first().location().page()
   align(center,move(dy:3.5pt,box(numbering(f,here().page()-start+if f=="i"{2}else{1}))))
 }
 set page(numbering:"i",footer:front("i"),footer-descent:18pt)
 [#metadata(none)<unt-front>]
 if has("abstract-en") or has("abstract"){
   head([ABSTRACT])
   if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 }
 keyword-notice()
 if not blind and author not in (none, ""){
   flip()
   [#metadata(none)<unt-copy>]
   v(220pt,weak:false)
   lines(([Copyright #year by #author],),leading:15.6pt)
 }
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGMENTS]);s("acknowledgements")}
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let start=query(if fr{<unt-front>}else{<unt-body>}).first().location().page()
   let p=numbering(if fr{"i"}else{"1"},l.page()-start+if fr{2}else{1})
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:36pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();head([TABLE OF CONTENTS],listed:false)
 block(width:100%,above:0pt,below:15.6pt,align(right,flush([Page])))
 context{
   let copy=query(<unt-copy>)
   for h in query(heading.where(outlined:true)){
     if h.body!=[ABSTRACT] and copy.len()>0{row([COPYRIGHT NOTICE],copy.first().location());copy=()}
     let raw=h.body
     let b=if raw.has("children"){raw.children.map(q=>if q.func()==linebreak{[ ]}else{q}).join()}else{raw}
     row(b,h.location(),depth:h.level - 1)
   }
   if copy.len()>0{row([COPYRIGHT NOTICE],copy.first().location())}
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();head(h)
       if k==table{block(width:100%,above:0pt,below:gap,align(right,flush([Page])))}
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#box(width:36pt,n)#e.caption.body],e.location())
       }
     }
   }
 }
 // Keep legacy text fields and writable manuscript slots. Plain duplicate text is printed once.
 let plain(c)={
   if c==none or c==[]{""}
   else if c==[ ] or c.func() in (parbreak,linebreak){" "}
   else if c.func()==text{c.text}
   else if c.func()==metadata or c.func()==(context none).func(){""}
   else if c.has("children"){
     let pieces=c.children.map(plain)
     if pieces.any(x=>x==none){none}else{pieces.join()}
   }else{none}
 }
 let norm(x)=x.replace(regex("\s+")," ").replace(regex("^ +| +$"),"")
 for (k,h) in (("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS])){
   let legacy=m(k)
   let content=s(k)
   if legacy!="" or has(k){
     flip()
     head(h)
     let slot-text=if has(k){plain(content)}else{none}
     let duplicate=legacy!="" and slot-text!=none and norm(legacy)==norm(slot-text)
     if legacy!="" and not duplicate{legacy}
     if has(k){
       if legacy!="" and not duplicate{parbreak()}
       content
     }
   }
 }
 set page(numbering:"1",footer:front("1"))
 [#metadata(none)<unt-body>]
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flush(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{18pt}else{measure(flush(f.caption.body),width:cap-width).height+18pt}
   set block(breakable:measure(f.body,width:cap-width).height+h>635pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,appendix:false)={
   let body=()
   let h=none
   let all=()
   let useful(x)=x.func() not in (parbreak,metadata,(context []).func()) and x not in ([],[ ])
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let marker=none
       let j=body.len() - 1
       while j>=0{
         let x=body.at(j)
         if x.func()==(context []).func(){marker=x;let removed=body.remove(j);break}
         if useful(x){break}
         j -= 1
       }
       let pre=if appendix and h==none and all.len()==0{body}else{()}
       if h!=none or (not appendix and body.any(useful)){all.push((h,body))}
       h=e;body=(if marker==none {()}else{(marker,)})+pre
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
   if anchor {c.first()}
   if h!=none{head([CHAPTER #str(i+1) #linebreak()#upper(h.body)],target:h.at("label",default:none))}
   oni-run-in-headings((if anchor {c.slice(1)}else{c}).join(),levels:(5,6))
 }
 if has("appendix"){
   for (i,(h,c)) in parts(s("appendix"),appendix:true).enumerate(){
     flip()
     v(295.7pt,weak:false)
     let tag=[APPENDIX #numbering("A",i+1)]
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     head(if h==none{tag}else{[#tag #linebreak()#upper(h.body)]},target:if h==none{none}else{h.at("label",default:none)})
     let body=if anchor {c.slice(1)}else{c}
     if body.any(y=>y.func() not in (parbreak,metadata,(context []).func()) and y not in ([],[ ])){flip();oni-run-in-headings(body.join(),levels:(5,6))}
   }
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}