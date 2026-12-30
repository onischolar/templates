#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let credential=m("degree-abbreviation")
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let split(x)=x.split(regex("\\s*;\\s*")).filter(x=>x!="")
 let advisors=if blind{()}else{split(m("supervisors"))}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("program")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(", ")
 let prelim=m("prelim-numbers",d:true)
 let phase=state("uta-roman",true)
 let flip()=pagebreak(weak:true)
 let gap=15.6pt

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ETD submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[The University of Texas at Arlington]
 let cover-date=if phd { [for the degree of #degree at] }else{[for the degree of #degree#if prog!="" [ in #prog] at]}
 context{
   let folks=advisors.map(n=>[#n, Supervising Professor])+members
   let committee=block(width:100%,above:0pt,below:0pt,{
     lines(([Supervising Committee:],),align-to:left)
     if folks.len()>0{
       v(15.6pt,weak:false)
       block(width:100%,above:0pt,below:0pt,inset:(left:36pt),lines(folks,align-to:left))
     }
   })
   let parts=(
     (if phd{67.8pt}else{66.7pt},lines((upper(title),))),
     (70.8pt,lines(([by],upper(author)),leading:gap)),
     (98.4pt,lines((if phd{[DISSERTATION]}else{[THESIS]},))),
     (15.6pt,lines(([Submitted in partial fulfillment of the requirements],cover-date,inst,date))),
     (64pt,lines(([Arlington, Texas],))),
     (29.4pt,committee),
   )
   let ht=parts.map(x=>measure(x.last(),width:468pt).height).sum()
   let gs=parts.map(x=>x.first()).sum()
   let fit=calc.min(1,calc.max(0,(642pt-ht)/gs))
   for (g,c) in parts{if g>0pt{v(g*fit,weak:false)};c}
 }
 let folio(f)=context align(center,move(dy:-10.5pt,box(counter(page).display(f))))
 set page(numbering:if prelim{"i"}else{none},footer:if prelim{folio("i")}else{none},footer-descent:18pt)
 head([ABSTRACT])
 lines((title,),leading:gap)
 v(43.2pt,weak:false)
 lines(([#author#if credential!="" and not blind{[, #credential]}],[#inst#if year!=""{[, #year]}]),leading:gap)
 v(43.2pt,weak:false)
 if advisors.len()>0{
   lines(([#(if advisors.len()==1{"Supervising Professor"}else{"Supervising Professors"}): #advisors.join(", ")],))
   v(43.2pt,weak:false)
 }
 if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 keyword-notice()
 if m("copyright",d:false) and not blind and author!=""{
   {set page(footer:none);v(284.3pt,weak:false);lines(([Copyright by],author,year))}
 }
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGEMENTS]);s("acknowledgements")}
 if not blind and m("dedication")!=""{flip();head([DEDICATION],listed:false);m("dedication")}
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let p=if fr and not prelim{[]}else{numbering(if fr{"i"}else{"1"},counter(page).at(l).first())}
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();head([TABLE OF CONTENTS],listed:false)
 context{
   for h in query(heading.where(outlined:true)){
     let raw=h.body
     let b=if raw.has("children"){raw.children.map(q=>if q.func()==linebreak{[ – ]}else{q}).join()}else{raw}
     row(b,h.location(),depth:h.level - 1)
   }
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();head(h)
       block(width:100%,above:0pt,below:gap,grid(columns:(1fr,30pt),align:(left,right),flush(tag),flush([Page])))
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,h) in (("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS])){
   if m(k)!=""{flip();head(h);m(k)}
 }
 set page(numbering:"1",footer:folio("1"))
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
   let w=468pt
   let h=if f.caption==none{40pt}else{measure(flush(f.caption.body),width:w).height+20pt}
   let t=if f.body.func()==table{f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let hdr=t.fields().at("children",default:()).find(x=>x.func()==table.header)
   let long=measure(f.body,width:w).height+h>648pt
   set block(breakable:long,above:27.6pt,below:27.6pt)
   if long and f.caption!=none and f.numbering!=none and hdr!=none{
     let eq=t.columns.all(c=>c==auto)
     let tw=if eq{w}else{measure(t,width:w).width}
     let anchor=f.location()
     let num=numbering(f.numbering,..f.caption.counter.at(anchor))
     let continuation=block(width:w,above:0pt,below:0pt,flush([#f.supplement #num (Cont.)]))
     set table(stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
     show table.cell:cell=>context{
       let header=cell.y==0
       let continued=header and here().page()>anchor.page()
       let g=if continued{measure(continuation,width:w).height+10pt}else{0pt}
       block(above:0pt,below:0pt,width:if eq{tw*cell.colspan/t.columns.len()}else{auto},{
         if header and cell.x==0{
           if continued{place(top+left,pdf.artifact(continuation))}
           place(top+left,dy:g - 3pt,line(length:tw,stroke:.55pt))
         }
         if continued{v(g,weak:false)}
         flush(cell)
       })
     }
     f
   }else{f}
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
       if appendix and h==none and all.len()==0{
         h=e;body=(if marker==none{()}else{(marker,)})+body
       }else{
         if h!=none or body.any(useful){all.push((h,body))}
         h=e;body=if marker==none {()}else{(marker,)}
       }
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
   if anchor {c.first()}
   if h!=none{keep-label(h,head([CHAPTER #str(i+1) #linebreak()#upper(h.body)]))}
   (if anchor {c.slice(1)}else{c}).join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,c)) in parts(s("appendix"),appendix:true).enumerate(){
     flip()
     let tag=[APPENDIX #numbering("1",i+1)]
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     keep-label(h,head(if h==none{tag}else{[#tag #linebreak()#upper(h.body)]}))
     (if anchor {c.slice(1)}else{c}).join()
   }
 }
}
