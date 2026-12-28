#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let rebuttal=meta.at("cvf_rebuttal",default:false)
  let kind=meta.at("cvf_venue",default:"cvpr-2027")
  let wacv=kind=="wacv-2027"
  let iccv=kind=="iccv-2025"
  let three-dv=kind=="3dv" or kind=="3dv-2027"
  let conf=if wacv {"WACV"} else if iccv {"ICCV"} else if three-dv {"3DV"} else {"CVPR"}
  let year=meta.at("cvf_year",default:if iccv{"2025"}else if three-dv{""}else{"2027"})
  let supp=meta.at("cvf_supplement",default:false) and not rebuttal
  let blind=meta.is_blind or rebuttal
  let named=not blind and not supp
  let aa=if named {meta.authors} else {()}
  let source-id=meta.at("paper_id",default:"")
  let id=if conf!="CVPR" and blind and source-id!=none and source-id!="" {str(source-id).clusters().slice(0,calc.min(14,str(source-id).clusters().len())).join("")} else {""}
  let track=if wacv and blind {meta.at("wacv_track",default:"")} else {""}
  let tnames=(algorithms:"Algorithms Track",applications:"Applications Track",datasets:"Datasets Track")
  let track-label=if track==none {""} else {tnames.at(track,default:"")}
  let tc=if track=="algorithms" {rgb("#e61a1a")} else if track=="datasets" {rgb("#4c4c99")} else {rgb("#4c994c")}
  let support=if wacv {tc} else {rgb("#8080ff")}
  let linkcolor=rgb("#367dbd")
  let mark=if id=="" {""} else {"#"+id}
  let review-tag=[#conf#if year!=""{[ #year]} Submission#if mark!="" {h(.25em); mark}#". CONFIDENTIAL REVIEW COPY. DO NOT DISTRIBUTE."]
  let show-pages=not rebuttal and (blind or meta.at("cvf_page_numbers",default:false))
  let ruler=if blind {
    n=>text(font:latin-sans,size:8pt,weight:"bold",fill:support,"0"*calc.max(0,3 - str(n).len())+str(n))
  } else {none}
  let headline=if rebuttal {12pt} else {14.4pt}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set columns(gutter:22.5pt)
  set page(paper:"us-letter",margin:(left:58.5pt,right:58.5pt,top:if rebuttal {63pt} else {72pt},bottom:80.5pt),
    columns:2,footer-descent:23pt,
    footer:context if show-pages {
      set text(font:latin-serif,size:10pt)
      set par.line(numbering:none)
      align(center,counter(page).display("1"))
    },
    foreground:if blind {
      set text(font:latin-sans,size:8pt,fill:support,weight:"bold",top-edge:.8em,bottom-edge:0pt)
      let corner=align(center,block(width:46pt,[
        #text(size:9pt,conf)
        #if mark!="" {linebreak();mark}
      ]))
      place(top+left,dx:6pt,dy:if conf=="CVPR" {22pt} else {16pt},corner)
      place(top+left,dx:554.5pt,dy:if conf=="CVPR" {22pt} else {16pt},corner)
      place(top+left,dx:58.5pt,dy:if wacv and track-label!="" {33pt} else {37.6pt},align(center,block(width:495pt,{
        if wacv and track-label!="" {
          [#conf#if year!=""{[ #year]} Submission#if mark!="" {h(.25em);mark}#"." #box(stroke:.5pt+support,inset:2pt,[#track-label#"."]) CONFIDENTIAL REVIEW COPY. DO NOT DISTRIBUTE.]
        } else {review-tag}
      })))
    } else {none})
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:12pt,all:true),justify:true)
  show regex("\\S{38,}"): t=>t.text.clusters().chunks(7).map(p=>p.join("")).join(sym.zws)
  show link: set text(fill:linkcolor)
  set heading(numbering:if rebuttal {"A.1.1."} else {"1.1."})
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:8pt,below:7pt,sticky:true)
  show heading.where(level:2): set text(size:11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): it=>{
    if blind {block({set par(first-line-indent:0pt); set par.line(numbering:ruler,number-margin:left,number-clearance:21.25pt); par([#sym.zws#box(width:100%,it)])})} else {it}
  }
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])}
    else {it}
  }
  set table(inset:(x:4pt,y:2.6pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure: set par.line(numbering:none)
  show figure.caption: set text(size:if rebuttal {8pt} else {9pt})
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body} else {[#it.supplement #it.counter.display(it.numbering). #it.body]}
    layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap))
  }
  show footnote.entry: set par.line(numbering:none)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  set footnote.entry(clearance:8pt,gap:4pt,separator:line(length:1.2in,stroke:.4pt))
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): oni-raw-block
  let author(a)=block(width:100%,sticky:true,align(center,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4.2pt,justify:false)
    block(text(size:12pt,a.name))
    for affiliation in a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="") {block(text(size:12pt,affiliation))}
    let email=a.at("email",default:""); let home=a.at("url",default:"")
    if email!="" {block(text(size:9pt,font:mono-stack,link("mailto:"+email,email)))}
    else if home!="" {block(text(size:9pt,font:mono-stack,link(home,home)))}
  }))
  let formal={
    set par(first-line-indent:0pt,leading:5pt,spacing:3pt,justify:false)
    if not rebuttal {v(32.9pt)}
    align(center,block(sticky:not rebuttal,text(size:headline,weight:"bold",meta.title)))
    if supp {v(7pt);align(center,text(size:14.4pt)[Supplementary Material]);v(17pt)}
    else if blind and not rebuttal {
      v(26pt)
      align(center,text(size:12pt)[Anonymous #conf #if wacv and track-label!="" {box(stroke:.55pt+tc,inset:2.4pt,text(fill:tc,track-label));[ ]}submission])
      if id!="" {v(if wacv {17pt} else {15pt});align(center,text(size:12pt)[Paper ID #id])}
      v(if wacv {34pt} else if iccv {32.5pt} else {31.2pt})
    } else if not rebuttal and aa.len()>0 {
      v(25pt)
      let cols=calc.min(aa.len(),3)
      let w=if cols==1 {480pt} else if cols==2 {125pt} else {151pt}
      align(center,grid(columns:(w,)*cols,column-gutter:12pt,row-gutter:12pt,..aa.map(author)))
      v(34pt)
    } else {v(if rebuttal {3pt} else {15pt})}
  }
  context {
    if measure(formal,width:495pt).height > 560pt {
      set page(columns:1)
      formal
    } else {place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,formal))}
  }
  if not supp and not rebuttal and "teaser" in slots {
    context {
      let asset=slots.teaser
      if measure(asset,width:495pt).height>500pt {set page(columns:1);asset}
      else {place(top+left,scope:"parent",float:true,block(width:100%,asset))}
    }
  }
  set par.line(numbering:ruler,number-margin:left,number-clearance:21.25pt)
  if "abstract" in slots and not rebuttal and not supp {
    align(center,block(sticky:true,{set par.line(numbering:none);text(size:12pt,weight:"bold")[Abstract]}))
    v(16pt)
    block({
      set text(style:"italic")
      set par(first-line-indent:0pt,leading:4pt)
      slots.abstract
    })
    v(19pt)
  }
  let flow(doc, pattern:if rebuttal {"A.1.1."} else {"1.1."})={
    let ns=if doc.func()==[].func() {doc.children} else {(doc,)}
    let h3=none; let run=[]; let started=false
    let prose(h3,run)={
      block(above:7pt,below:0pt,height:0pt,sticky:true,{show heading: _=>[];h3})
      block(above:0pt,{
        set par(first-line-indent:0pt)
        let prefix=context numbering(pattern,..counter(heading).get())
        [#strong[#prefix #h3.body.]#h(.55em)#run]
      })
    }
    for it in ns {
      if it.func()==heading and it.depth==3 {if h3!=none {prose(h3,run)};h3=it;run=[];started=false}
      else if h3==none {it}
      else if it.func()==heading or (started and it.func()==parbreak) {
        prose(h3,run);h3=none;run=[];started=false
        if it.func()==heading {it}
      } else if it.func()!=parbreak and (started or repr(it.func())!="space") {started=true;run+=it}
    }
    if h3!=none {prose(h3,run)}
  }
  if supp and "supplementary-material" in slots {flow(slots.at("supplementary-material"))} else {flow(slots.body)}
  if "appendix" in slots and (not supp or "supplementary-material" not in slots) {counter(heading).update(0);set heading(numbering:"A.1.");flow(slots.appendix,pattern:"A.1.")}
  if supp and slots.at("supplementary-material",default:none) not in (none,[],[ ]) and slots.at("appendix",default:none) not in (none,[],[ ]){block(width:100%,above:6pt,text(style:"italic")[The appendix remains in the main paper; it is not included in this separate supplement file.])}
  if not supp and slots.at("supplementary-material",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included in this document. Enable Separate supplement to export it separately.]) }
  let ai=slots.at("ai-declaration",default:none)
  if not rebuttal and not supp {
    if blind and conf=="CVPR" and ai!=none {heading(numbering:none)[LLM Usage Statement];ai}
    else if named and ("acknowledgements" in slots or ai!=none) {
      heading(numbering:none)[Acknowledgements]
      if "acknowledgements" in slots {slots.acknowledgements}
      if ai!=none {ai}
    }
  }
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:if rebuttal {8pt} else {9pt},leading:3.4pt,entry-spacing:1pt)
  }
}
