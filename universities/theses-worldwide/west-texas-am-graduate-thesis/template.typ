#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

 let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let kind=if phd{"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=names.join(", ")
 let major=m("major-subject")
 let date=(m("month"),m("year")).filter(v=>v!="").join(" ")
 let gap=15.6pt
 let step=27.6pt
 let W=432pt
 let flip()=pagebreak(weak:true)
 let writing(x)=x.split("\n").filter(v=>v!="").map(v=>par(v)).join()
 let group(a)=a.join(linebreak())
 let txt(x,lead:gap)={set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false);x}
 let cl(x,lead:gap)=block(width:100%,above:0pt,below:0pt,breakable:false,align(center,txt(x,lead:lead)))

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the Vireo submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:if phd{108pt}else{72pt}),numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular",style:"normal")
 show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,outlined:listed)
 let deep(c,listed:true)={
   v(72pt,weak:false)
   head(c,listed:listed)
 }
 let folio()=context{
   let p=here().page()
   let b=query(<wta-body>).first(default:none)
   let main=b!=none and p>=b.location().page()
   if p>1{align(center,move(dx:-18pt,dy:-12pt,box(numbering(if main{"1"}else{"i"},if main{p - b.location().page()+1}else{p}))))}
 }
 context{
   let cover=cl(upper(title),lead:1.8pt)
   let who=cl(group(([by],author)),lead:gap)
   let req=cl(group(([A #kind Submitted in Partial Fulfillment],
       [of the Requirements for the Degree])),lead:gap)
   let dp=cl(group((degree,[Major Subject: #major])),lead:gap)
   let inst=cl(group(([West Texas A&M University],[Canyon, Texas])),lead:gap)
   let full=cover+who+req+dp+inst+cl(date)
   let drop=calc.max(9pt,calc.min(if phd{77pt}else{72pt},(560pt-measure(full,width:W).height)/3))
   v(72pt,weak:false);cover
   v(drop,weak:false);who
   v(30pt,weak:false);req
   v(30pt,weak:false);dp
   v(if phd{calc.min(49pt,drop)}else{drop},weak:false);inst
   v(if phd{15.6pt}else{30pt},weak:false);cl(date)
 }
 set page(numbering:"i",footer:folio(),footer-descent:36pt)
 if not blind and m("preface")!=""{
   deep([PREFACE]);writing(m("preface"));flip()
 }
 if has("abstract"){
   deep([ABSTRACT],listed:false)
   block(above:gap,below:gap,{set par(first-line-indent:0pt);s("abstract")})
 }
 keyword-notice()
 if not blind and (has("acknowledgements") or m("acknowledgements")!=""){
   flip();deep([ACKNOWLEDGEMENTS]);
   if has("acknowledgements"){s("acknowledgements")}else{writing(m("acknowledgements"))}
 }
 let flat(c)=if c.has("children"){c.children.map(e=>if e.func()==linebreak{[ ]}else{e}).join()}else{c}
 let row(c,l,depth:0)=context{
   let b=query(<wta-body>).first().location().page()
   let n=numbering(if l.page() < b{"i"}else{"1"},if l.page() < b{l.page()}else{l.page() - b+1})
   block(width:100%,above:0pt,below:gap,breakable:false,txt(
     grid(columns:(1fr,26pt),column-gutter:2pt,align:(left+top,right+bottom),
       block(above:0pt,below:0pt,inset:(left:24pt*calc.min(4,depth)),
         link(l,[#c #box(width:1fr,pdf.artifact(repeat(gap:1.4pt,[.]))) ])),
       link(l,n)),lead:1.8pt))
 }
 flip();deep([TABLE OF CONTENTS],listed:false)
 v(step,weak:false)
 context{
   grid(columns:(1fr,26pt),align:(left,right),[Chapter],[Page]);v(gap)
   for h in query(heading.where(outlined:true)){
     let c=if h.level==1{query(<wta-chapter>).find(m=>m.location().page()==h.location().page())}else{none}
     let a=if c==none{flat(h.body)}else{[#c.value. #flat(h.body)]}
     row(a,h.location(),depth:h.level - 1)
   }
 }
 context{
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES]),("image-list",[LIST OF ILLUSTRATIONS])){
     let fs=query(figure.where(kind:k)).filter(x=>x.caption!=none and x.outlined)
     if fs.len()>0{
       flip();deep(h)
       grid(columns:(1fr,26pt),align:(left,right),[#{if k==table{[Table]}else if k==image{[Figure]}else{[Illustration]}}],[Page]);v(1.8pt)
       for f in fs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row([#f.supplement #n. #flat(f.caption.body)],f.location())
       }
     }
   }
 }
 for (k,h) in (("illustrations",[LIST OF ILLUSTRATIONS]),("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS])){
   if has(k) or m(k)!=""{flip();deep(h);if has(k){s(k)}else{writing(m(k))}}
 }
 set page(numbering:"1")
 [#metadata(none)<wta-body>]
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:9pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:"image-list"):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:"image-list"):set figure(supplement:[Image])
 set figure.caption(separator:[. ])
 show figure.caption:x=>if x.kind in (table,image,"image-list"){
   block(width:100%,above:0pt,below:0pt,sticky:x.kind==table,align(left,txt(x,lead:1.8pt)))
 }else{x}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{14pt}else{measure(txt(f.caption.body,lead:1.8pt),width:W).height+22pt}
   set block(breakable:measure(f.body,width:W).height+h>628pt,above:step,below:step)
   align(left,f)
 }
 let img(f)=if f.placement==none{
   block(width:100%,above:step,below:step,align(left,f))
 }else{set place(clearance:calc.max(step,place.clearance.to-absolute()));f}
 show figure.where(kind:image):img
 show figure.where(kind:"image-list"):img
 show footnote.entry: n=>text(size:10pt,txt(n,lead:1.8pt))
 show quote.where(block:true):q=>block(inset:(left:36pt),above:gap,below:gap,txt(q.body,lead:1.8pt))
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c)={
   let ns=if c.has("children"){c.children}else{(c,)}
   let out=()
   let chunks=()
   let h=none
   let anchors=()
   let valid(v)=not (v.func() in (parbreak,metadata,(context []).func())) and v not in ([],[ ])
   for x in ns{
     if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
       let a=if chunks.len()>0 and chunks.last().func()==(context []).func(){(chunks.pop(),)}else{()}
       if h!=none or chunks.any(valid){out.push((h,anchors,chunks))}
       h=x
       anchors=a
       chunks=()
     }else{chunks.push(x)}
   }
   if h!=none or chunks.any(valid){out.push((h,anchors,chunks))}
   out
 }
 for (i,(h,anchors,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchors.join()
   if h!=none{
     [#metadata(numbering("I",i+1))<wta-chapter>]
     v(72pt,weak:false)
     cl([CHAPTER #numbering("I",i+1)])
     v(if phd{13.8pt}else{20.4pt},weak:false)
     show heading:set par(leading:1.8pt)
     rehead(h,upper(h.body))
   }
   a.join()
 }
 if has("endnotes"){
   flip();deep([NOTES])
   text(size:10pt,txt(s("endnotes"),lead:1.8pt))
 }
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   flip();deep(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 for (i,(h,anchors,a)) in parts(s("appendix")).enumerate(){
   flip()
   anchors.join()
   let n=numbering("A",i+1)
   v(72pt,weak:false);rehead(h,if h==none{[APPENDIX #n]}else{[APPENDIX #n: #upper(h.body)]})
   a.join()
 }
}
