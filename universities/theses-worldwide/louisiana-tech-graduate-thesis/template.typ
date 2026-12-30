#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let apa=m("layout",d:"numbered")=="apa"
 let kind=if phd{"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=names.join(", ")
 let title=m("title")
 let college=m("college")
 let date=(m("month"),m("year")).filter(v=>v!="").join(" ")
 let existing=m("prior-degree")
 let phase=state("lt-main",false)
 let gap=15.6pt
 let W=432pt
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:72pt),numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading.where(level:1):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading.where(level:2):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading.where(level:3):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)

 show heading:set text(size:12pt,weight:"regular")
 show heading.where(level:1):set block(above:gap,below:gap,sticky:true)
 show heading.where(level:2):set block(above:gap,below:gap,sticky:true)
 show heading.where(level:3):set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:1):set text(weight:"bold")
 show heading.where(level:2):set align(if apa{left}else{center})
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:2):set block(above:27.6pt)
 show heading.where(level:3):set text(weight:if apa{"bold"}else{"regular"},style:if apa{"italic"}else{"normal"})
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)} else {r}
 let ending(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:4):h=>if apa{strong(ending(h.body));text(weight:"regular")[ ]}else{block(above:gap,below:gap,sticky:true,{set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false);h})}
 show heading.where(level:5):h=>if apa{strong(emph(ending(h.body)));text(weight:"regular")[ ]}else{block(above:gap,below:gap,sticky:true,{set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false);h})}
 let flatten(c)=if c.has("children"){c.children.map(x=>if x.func()==linebreak{[ ]}else{x}).join()}else{c}
 let txt(c,leading:1.8pt)={set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false);c}
 let centered(c,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(center,txt(c,leading:leading)))
 let top-section(c,listed:true,old:none)={
   [#metadata(none)<lt-first>]
   v(73pt,weak:false)
   tagged-h(old,heading(c,level:1,outlined:listed,numbering:none))
 }
 let attach-page(t,f,approval:false)={
   flip()
   [#metadata(none)<lt-hidden>]
   if approval{
     v(134pt,weak:false)
     centered(strong(t))
     v(25pt,weak:false)
     centered(f)
     v(20pt,weak:false)
     centered(upper(title))
     if author!=""{v(12pt,weak:false);centered(author)}
     v(30pt,weak:false)
     align(center,grid(columns:(50pt,160pt),row-gutter:14pt,align:left,[Author],line(length:160pt,stroke:.5pt),[Date],line(length:160pt,stroke:.5pt)))
   }else{
     centered([LOUISIANA TECH UNIVERSITY#linebreak()THE GRADUATE SCHOOL],leading:15.6pt)
     v(36pt,weak:false)
     align(right,txt(date))
     v(24pt,weak:false)
     centered(strong(t))
     v(12pt,weak:false)
     centered(f)
     v(28pt,weak:false)
     centered(upper(title))
     if author!=""{v(12pt,weak:false);centered(author)}
     v(18pt,weak:false)
     centered(degree)
   }
   v(1fr)
   v(28pt,weak:false)
 }
 let folio(at,lower)=context{
   let p=here().page()
   let h=query(<lt-hidden>).any(x=>x.location().page()==p)
   let first=query(<lt-first>).any(x=>x.location().page()==p)
   let begin=query(<lt-body>).first(default:none)
   let modern=begin!=none and p>=begin.location().page()
   if not h and (p>1) and lower==first{
     let num=numbering(if modern{"1"}else{"i"},if modern{p - begin.location().page()+1}else{p})
     align(if lower{center}else{right},text(size:12pt,num))
   }
 }
 [#metadata(none)<lt-hidden>]
 context{
   let top=centered(upper(title),leading:1.8pt)
   let by=centered([by])
   let who=centered([#author#if existing!="" and not blind{[, #existing]}])
   let req=centered([A #kind Presented in Partial Fulfillment#linebreak()of the Requirements for the Degree#linebreak()#degree])
   let inst=centered([#if college!=""{[COLLEGE OF #upper(college)#linebreak()]}LOUISIANA TECH UNIVERSITY])
   let items=((64.6pt,top),(87.5pt,by),(114.6pt,who),(266.4pt,req),(444pt,inst),(510.2pt,centered(date)))
   let end=0pt
   for(i,(pos,item))in items.enumerate(){
     let y=calc.max(pos,end+if i==2{13.8pt}else{0pt})
     v(y - end,weak:false)
     item
     end=y+measure(item,width:W).height
   }
 }
 set page(numbering:"i",header:folio("i",false),footer:folio("i",true),header-ascent:24.8pt,footer-descent:7.8pt)
 attach-page([SIGNATURE APPROVAL PAGE],if phd{[GS Form 13A]}else{[GS Form 13]})
 if has("abstract"){flip();top-section([ABSTRACT]);s("abstract");keyword-note}
 attach-page([APPROVAL FOR SCHOLARLY DISSEMINATION],if phd{[GS Form 14A]}else{[GS Form 14]},approval:true)
 if not blind and (has("dedication") or m("dedication")!=""){
   flip();top-section([DEDICATION]);if has("dedication"){s("dedication")}else{m("dedication")}
 }
 let bib(head)=if head!=""{upper(head)}else{[REFERENCES]}
 let row(c,l,indent:0pt,prefix:[])=context{
   let fr=not phase.at(l)
   let start=query(<lt-body>).first().location().page()
   let n=numbering(if fr{"i"}else{"1"},if fr{l.page()}else{l.page() - start+1})
   let lead=if prefix==[]{none}else{prefix}
   block(width:100%,above:0pt,below:gap,breakable:false,txt(
     grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
       block(inset:(left:indent),above:0pt,below:0pt,{
         link(l,[#if lead!=none{[#lead ]}#c #box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.])))])
       }),link(l,n))))
 }
 context{
   let entries=query(heading.where(outlined:true))
   if entries.len()>0{
   flip();top-section([TABLE OF CONTENTS],listed:false)
   for h in entries{
     let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
     row(flatten(h.body),h.location(),indent:calc.min(6,h.level - 1)*12pt,prefix:n)
   }
   }
 }
 context {
   for (k,t) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let fs=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if fs.len()>0{
       flip();top-section(t)
       for f in fs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row(flatten(f.caption.body),f.location(),prefix:[#f.supplement #n#if not apa{[:]}])
       }
     }
   }
 }
 for (k,h) in (("acknowledgements",[ACKNOWLEDGMENTS]),("preface",[PREFACE])){
   if not blind and (has(k) or m(k)!=""){flip();top-section(h);if has(k){s(k)}else{m(k)}}
 }
 set page(numbering:"1")
 [#metadata(none)<lt-body>]
 counter(page).update(1)
 phase.update(true)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:12pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[: ])
 show figure.caption:c=>if c.kind in (table,image){context{
   let single=measure(txt(c),width:W).height<=12.1pt
   let line=if apa{[#strong([#c.supplement #numbering(c.numbering,..c.counter.at(c.location()))])#linebreak()#emph(c.body)]}else{c}
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(if not apa and c.kind==image and single{center}else{left},txt(line)))
 }}else{c}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{12pt}else{measure(txt(f.caption.body),width:W).height+if apa{38pt}else{25pt}}
   set block(breakable:measure(f.body,width:W).height+h>610pt,above:24pt,below:24pt)
   align(center,f)
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:24pt,below:24pt,align(center,f))
 }else{set place(clearance:calc.max(24pt,place.clearance.to-absolute()));f}
 let parts(c,app:false)={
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
       let lead=if app and h==none and all.len()==0{body}else{()}
       if h!=none or (not app and body.any(useful)){all.push((h,body))}
       h=e;body=(if marker==none {()}else{(marker,)})+lead
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 let scope(sub,a)={
   counter(figure.where(kind:table)).update(0)
   counter(figure.where(kind:image)).update(0)
   counter(math.equation).update(0)
   let n(..v)=sub+"-"+str(v.pos().last())
   let eq(..v)="("+n(..v)+")"
   let hn(..v)=sub+"."+v.pos().slice(1).map(str).join(".")
   set figure(numbering:n)
   set math.equation(numbering:eq,supplement:[Equation])
   set heading(numbering:if apa{none}else{hn})
   if apa{oni-run-in-headings(a.join())}else{a.join()}
 }
 for (i,(h,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let n=str(i+1)
   let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
   if anchor {a.first()}
   if h!=none{top-section([CHAPTER #n #linebreak()#upper(h.body)],old:h)}
   else if i==0{[#metadata(none)<lt-first>]}
   counter(heading).update((i + 1,0))
   scope(n,if anchor {a.slice(1)}else{a})
 }
 if not has("abstract") {keyword-note}
 for (i,(h,a)) in parts(s("appendix"),app:true).enumerate(){
   if h==none and not a.any(x=>x.func()!=parbreak and x not in ([],[ ])){continue}
   let n=numbering("A",i+1)
   flip()
   let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
   if anchor {a.first()}
   top-section(if h==none{[APPENDIX #n]}else{[APPENDIX #n #linebreak()#upper(h.body)]},old:h)
   let body=if anchor{a.slice(1)}else{a}
   if body.any(x=>x.func() not in (parbreak,metadata,(context []).func()) and x not in ([],[ ])){flip();counter(heading).update((i + 1,0));scope(n,body)}
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();top-section(bib(m("references-title")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if not blind and (has("vita") or m("vita")!=""){flip();top-section([VITA]);if has("vita"){s("vita")}else{m("vita")}}
}
