#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-considerations", "anonymous-ethics-considerations"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let euro=meta.at("conference_format",default:"sp")=="eurosp"
  let usec=meta.at("conference_format",default:"sp")=="usec"
  let title=if euro and meta.at("eurosp_sok",default:false) and not meta.title.starts-with("SoK:"){"SoK: "+meta.title}else{meta.title}
  let data=slots.at(if blind{"data-availability-blind"}else{"data-availability"},default:[])
  let app=slots.at("appendix",default:[])
  let has(c)=c not in (none,[],[ ])
  let width=if euro{210mm - 108pt}else{504pt}
  let gutter=18pt
  let height=if euro{297mm - 144pt}else{648pt}
  let setup=(paper:if euro{"a4"}else{"us-letter"},margin:(x:54pt,y:72pt),header:none,footer:none,numbering:none)
  set document(title:title,author:authors.map(a=>a.name))
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:1.2pt,spacing:1.2pt,first-line-indent:(amount:15pt,all:true))
  let nums(..a)=numbering("1.1.",..a.pos())
  set heading(numbering:nums)
  let caps(c)=c
  show heading:x=>context{
    let text-block=if x.numbering==none{x.body}
      else{[#numbering(x.numbering,..counter(heading).at(x.location())) #x.body]}
    if x.level<=2{
      block(width:100%,sticky:true,above:9pt,below:8pt,{
        set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
        text(size:if x.level==1{12pt}else{11pt},weight:"bold",text-block)
      })
    }else{
      [#text(text-block,weight:"bold",style:if x.level>=4{"italic"}else{"normal"}). ]
    }
  }

  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:if euro{"1"}else{"I"})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if usec{10pt}else{8pt})
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    if euro{[#it.supplement #it.counter.display(it.numbering). #smallcaps(upper(it.body))]}else{
      [#it.supplement #it.counter.display(it.numbering)]
      linebreak()
      caps(it.body)
    }
  }))
  show table:set text(size:if usec{10pt}else{8pt})
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt),stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show footnote.entry:set text(size:if usec{10pt}else{8pt})
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  let author-block(a)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(size:11pt,a.name)
    for key in ("department","affiliation","location","email","orcid"){
      let v=if (euro or usec) and key=="affiliation"{a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").join("; ")}else{a.at(key,default:"")}
      if v!=""{
        linebreak()
        if key=="department" or key=="affiliation"{emph(v)}
        else if key=="email"{link("mailto:"+v,v)}
        else{v}
      }
    }
  }))
  let front={
    v(21.5pt)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(center,block(below:20pt,text(size:14pt,weight:"bold",title)))
    if authors.len()>0{
      let limit=calc.min(3,authors.len())
      for group in authors.chunks(limit){
        let layout-cols=group.map(_=>1fr)
        grid(columns:layout-cols,column-gutter:8pt,row-gutter:5pt,..group.map(author-block))
        v(3pt)
      }
    }
  }
  context{
    let measured=measure(front,width:width).height
    if measured>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    }
  }
  let fund=if blind{""}else{meta.at("funding",default:"")}
  if euro and (has(data) or has(app)){
    footnote(numbering:n=>none,{[NB: appendices, if any, did not benefit from peer review.] ; if fund!=""{linebreak();fund}})
    counter(footnote).update(0)
  }else if fund!=""{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:if usec{10pt}else{9pt},weight:"bold");set par(first-line-indent:0pt,leading:2pt)
      [#emph[Abstract]—#abstracts.join(parbreak())]})
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{block({set text(size:if usec{10pt}else{9pt},weight:"bold");set par(first-line-indent:0pt)
    [#emph[Index Terms]—#if usec{terms.sorted(key:x=>lower(x)).join(", ")}else{terms.join(", ")}]})}
  oni-run-in-headings(slots.body,levels:(3,4))
  if "ethics-considerations" in slots{heading(numbering:none)[Ethics Considerations];slots.at("ethics-considerations")}
  if not blind and "competing-interests" in slots{heading(numbering:none)[Competing Interests];slots.at("competing-interests")}
  let ai=slots.at("ai-use",default:[])
  let anon-ack=slots.at("anonymous-acknowledgements",default:[])
  if (not blind and "acknowledgements" in slots) or has(ai) or has(anon-ack){
    heading(numbering:none)[Acknowledgment]
    if not blind and "acknowledgements" in slots{slots.acknowledgements;parbreak()}
    if has(anon-ack){anon-ack;parbreak()}
    if has(ai){ai}
  }
  if not euro and has(data){heading(numbering:none)[Data Availability];data}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:if usec{10pt}else{8pt},leading:2pt,entry-spacing:1.2pt)}
  else if usec and has(slots.at("bib_manual",default:none)){heading(numbering:none)[References];slots.at("bib_manual")}
  if euro and (has(data) or has(app)){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):x=>context block(width:100%,sticky:true,above:9pt,below:8pt,{
      set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
      set text(size:12pt,weight:"bold")
      if x.numbering!=none{[Appendix #numbering(x.numbering,..counter(heading).at(x.location())).];linebreak()}
      x.body
    })
    if has(data){heading[Data Availability];data}
    if has(app){oni-run-in-headings(app,levels:(3,4))}
  }else if "appendix" in slots and slots.appendix!=[]{
    let appendix={
      let a=slots.appendix
      let count=a.fields().at("children",default:(a,)).filter(x=>x.func()==heading and x.depth==1).len()
      counter(heading).update(0)
      if count<=1 {
        heading(numbering:none)[Appendix]
        set heading(numbering:none)
        oni-run-in-headings(a,levels:(3,4))
      } else {
        let app-num(..n)={
          let ns=n.pos()
          if ns.len()==1 {[Appendix #numbering("A",ns.first())]} else {numbering("A.1",..ns)}
        }
        set heading(numbering:app-num,supplement:[Appendix])
        oni-run-in-headings(a,levels:(3,4))
      }
    }
    context if measure(appendix,width:(width - gutter)/2).height < height/3{block(breakable:false,appendix)}else{appendix}
  }
}
