#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let export-file=meta.at("export_file",default:"review")
  let supplement=export-file=="supplement"
  let authors=if blind{()}else{meta.authors}
  let a4=false
  let anonymous-label=false
  let funding-at-end=false
  let sheet-width=if a4{210mm}else{8.5in}
  let sheet-height=if a4{297mm}else{11in}
  let width=43*12*72/72.27*1pt
  let gutter=12*72/72.27*1pt
  let height=56*12*72/72.27*1pt
  let top-margin=54pt+(9.25in - height)/2
  let margins=(x:(sheet-width - width)/2,top:top-margin,bottom:sheet-height - height - top-margin)
  let year=meta.at("conference_year",default:"")
  let doi=meta.at("published_doi",default:"")
  let start=meta.at("start_page",default:none)
  let head=context if here().page()==1 and not supplement {
    align(center,text(size:10pt,[Formal Methods in Computer-Aided Design #year]))
  }
  let foot=context {
    let pn=counter(page).get().first()
    if export-file=="final" and not blind and pn==1 {
      set text(font:latin-serif,size:8pt)
      line(length:25%,stroke:.5pt)
      v(2pt)
      grid(columns:(1fr,34%),column-gutter:10pt,
        if doi!="" {let u=if doi.starts-with("https://"){doi}else{"https://doi.org/"+doi};u},
        [This article is licensed under a Creative Commons Attribution 4.0 International License])
    } else if export-file=="final" and start not in (none,"") and pn>1 {
      align(center,text(size:8pt,str(int(start)+pn - 1)))
    }
  }
  let setup=(width:sheet-width,height:sheet-height,margin:margins,header:head,header-ascent:22pt,footer:foot,footer-descent:24pt,numbering:none)
  set document(title:meta.title,author:if supplement{()}else{authors.map(a=>a.name)})
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:10pt,all:true))
  let nums=(..a)=>{
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  let caps(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(depth:1):h=>block(width:100%,sticky:true,above:7pt,below:3pt,{
    set par(first-line-indent:0pt)
    align(center,text(size:10pt,weight:"regular",caps(titled(h))))
  })
  show heading.where(depth:2):h=>block(sticky:true,above:7pt,below:3pt,{
    set par(first-line-indent:0pt)
    text(size:10pt,style:"italic",weight:"regular",titled(h))
  })
  show heading.where(depth:3):h=>context{
    let n=counter(heading).at(h.location())
    text(size:10pt,weight:"regular",style:"italic",[#numbering(h.numbering,..n) #h.body: ])
  }
  show heading.where(depth:4):it=>context{
    let n=counter(heading).at(it.location())
    text(size:10pt,weight:"regular",style:"italic",[#numbering(it.numbering,..n) #it.body: ])
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  let author-block(a)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(size:11pt,a.name)
    for key in ("department","affiliation","location","email","orcid"){
      let v=if key=="affiliation"{a.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}).join("; ")}else{a.at(key,default:"")}
      if v!=""{
        linebreak()
        if key=="department" or key=="affiliation"{v}
        else if key=="email"{link("mailto:"+v,v)}
        else{v}
      }
    }
  }))
  let front={
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(center,block(below:if authors.len()>0{17.5pt}else{10pt},text(size:24pt,weight:"regular",meta.title)))
    if blind and anonymous-label { align(center,text(size:11pt,[Anonymous Authors])) }
    if authors.len()>0{
      let limit=calc.min(3,authors.len())
      for group in authors.chunks(limit){
        let layout-cols=group.map(_=>1fr)
        grid(columns:layout-cols,column-gutter:8pt,row-gutter:5pt,..group.map(author-block))
        v(3pt)
      }
    }
  }
  if not supplement{
  context{
    let measured=measure(front,width:width).height
    if measured>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:if authors.len()>0{27.5pt}else{12pt},block(width:100%,front))
    }
  }
  let fund=if blind{""}else{meta.at("funding",default:"")}
  if fund!="" and not funding-at-end{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:9pt,weight:"bold");set par(first-line-indent:(amount:10pt,all:true),leading:2pt)
      [#emph[Abstract]—#abstracts.join(parbreak())]})
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt)
    [#emph[Index Terms]—#terms.join(", ")]})}
  oni-run-in-headings(slots.body,levels:(3,4))
  if export-file=="review" and "appendix" in slots{
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(slots.appendix,levels:(3,4))
  }
  if export-file=="final" and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Appendix not included in the final paper. Select Separate appendix to export it separately, or Review with appendix to inspect the full manuscript.]) }
  let anonymous-ack=slots.at("anonymous-acknowledgements",default:none)
  if (not blind and ("acknowledgements" in slots or (funding-at-end and fund!=""))) or anonymous-ack not in (none,[],[ ]){
    heading(numbering:none)[Acknowledgment]
    if not blind {
      if funding-at-end and fund!=""{fund;parbreak()}
      if "acknowledgements" in slots{slots.acknowledgements;parbreak()}
    }
    if anonymous-ack not in (none,[],[ ]){anonymous-ack}
  }
  for (key,title) in (("data-availability",[Data Availability]),("ai-disclosure",[AI Disclosure])) {
    if slots.at(key,default:none) not in (none,[],[ ]) {
      heading(numbering:none,title)
      slots.at(key)
    }
  }
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:0pt)}
  else if slots.at("bib_manual",default:none)!=none{heading(numbering:none)[References];slots.at("bib_manual")}
  }else{
    place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,align(center,text(size:24pt,meta.title))))
    if "appendix" in slots{
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      oni-run-in-headings(slots.appendix,levels:(3,4))
    }
    if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:0pt)}
    else if slots.at("bib_manual",default:none)!=none{heading(numbering:none)[References];slots.at("bib_manual")}
  }
}
