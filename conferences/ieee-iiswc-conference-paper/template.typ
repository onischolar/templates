#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let kind=meta.at("paper_type",default:"regular")
  let prefix=if kind=="regular"{"Regular-"}else if kind=="tools"{"Tools-"}else{""}
  let actual-title=if meta.title.starts-with("Regular-") or meta.title.starts-with("Tools-"){meta.title}else{prefix+meta.title}
  let pid=meta.at("paper_id",default:"")
  let year=meta.at("conference_year",default:"")
  let authors=if blind{()}else{meta.authors}
  let a4=false
  let anonymous-label=false
  let funding-at-end=meta.at("funding_location",default:"first-page")=="end"
  let sheet-width=if a4{210mm}else{8.5in}
  let sheet-height=if a4{297mm}else{11in}
  let width=504pt
  let gutter=18pt
  let height=648pt
  let top-margin=72pt
  let margins=(x:(sheet-width - width)/2,top:top-margin,bottom:sheet-height - height - top-margin)
  let setup=(width:sheet-width,height:sheet-height,margin:margins,header:context if blind and here().page()==1{align(center,text(size:10pt,[IISWC #year Submission \##pid – Confidential Draft – Do NOT Distribute!!]))},footer:context align(center,counter(page).display("1")),numbering:none)
  set document(title:actual-title,author:authors.map(a=>a.name))
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:("Linux Libertine O",)+latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:true))
  set heading(numbering:"1.1")
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(depth:1):h=>block(sticky:true,above:12pt,below:6pt,{
    set par(first-line-indent:0pt)
    text(size:12pt,weight:"bold",titled(h))
  })
  show heading.where(depth:2):h=>block(sticky:true,above:9pt,below:4.2pt,{
    set par(first-line-indent:0pt)
    text(size:11pt,weight:"bold",titled(h))
  })
  show heading.where(depth:3):h=>text(size:10pt,weight:"bold",titled(h))
  show heading.where(depth:4):h=>text(size:10pt,style:"italic",titled(h))
  let caps(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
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
    align(center,block(below:10pt,text(size:17pt,weight:"bold",actual-title)))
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
  if fund!="" and not funding-at-end{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    heading(numbering:none)[Abstract]
    block({set text(size:10pt,style:"italic");set par(first-line-indent:0pt,leading:2pt)
      abstracts.join(parbreak())})
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt)
    [#emph[Index Terms]—#terms.join(", ")]})}
  oni-run-in-headings(slots.body,levels:(3,4))
  if "appendix" in slots{
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(slots.appendix,levels:(3,4))
  }
  let anonymous-ack=slots.at("anonymous-acknowledgements",default:none)
  if (not blind and ("acknowledgements" in slots or (funding-at-end and fund!=""))) or anonymous-ack not in (none,[],[ ]){
    heading(numbering:none)[Acknowledgment]
    if not blind {
      if funding-at-end and fund!=""{fund;parbreak()}
      if "acknowledgements" in slots{slots.acknowledgements;parbreak()}
    }
    if anonymous-ack not in (none,[],[ ]){anonymous-ack}
  }
  if slots.bibliography not in (none,[],[ ]){
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:0pt)
  }
}
