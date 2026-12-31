#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let pid=meta.at("paper_id",default:"")
  let width=511.2pt
  let gutter=7.2pt
  let height=669.6pt
  let margins=(x:.7in,top:.7in,bottom:1in)
  let fol=context align(center,text(counter(page).display("1"),size:9pt))
  let setup=(paper:"us-letter",margin:margins,header:none,footer:fol,footer-descent:19pt,numbering:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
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
    align(center,text(size:12pt,weight:"regular",caps(titled(h))))
  })
  show heading.where(depth:2):h=>block(sticky:true,above:7pt,below:3pt,{
    set par(first-line-indent:0pt)
    text(size:10pt,style:"italic",weight:"regular",titled(h))
  })
  show heading.where(depth:3):h=>context{
    let n=counter(heading).at(h.location())
    text(size:10pt,weight:"regular",style:"italic",[#if h.numbering!=none{numbering(h.numbering,..n)} #h.body: ])
  }
  show heading.where(depth:4):it=>context{
    let n=counter(heading).at(it.location())
    text(size:10pt,weight:"regular",style:"italic",[#if it.numbering!=none{numbering(it.numbering,..n)} #it.body: ])
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:h(.45em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  let author-block(a)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(size:11pt,a.name)
    for key in ("department","affiliation","location","email","orcid"){
      if key=="affiliation"{
        for u in a.affiliation_list{
          let v=if u.at("name_en",default:"")!=""{u.name_en}else{u.name}
          if v!=""{linebreak();v}
        }
      }else{
        let v=a.at(key,default:"")
        if v!=""{
          linebreak()
          if key=="email"{link("mailto:"+v,v)}else{v}
        }
      }
    }
  }))
  let front={
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if blind{
      block(width:100%,below:9pt,align(center,text(size:10pt,[
        HPCA 2027 Submission #if pid!=""{strong[\##pid]}else{strong[[Paper ID required]]} \
        Confidential Draft \ Do NOT Distribute!!
      ])))
    }
    align(center,block(below:10pt,text(size:24pt,weight:"regular",meta.title)))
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
  if fund!=""{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:9pt,weight:"bold");set par(first-line-indent:0pt,leading:2pt)
      [#emph[Abstract]—#abstracts.join(parbreak())]})
  }
  oni-run-in-headings(slots.body, levels: (3, 4))
  if not blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgment];slots.acknowledgements}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)}
  if slots.at("ai-use",default:none) not in (none,[],[ ]){
    heading(numbering:none)[AI use]
    slots.at("ai-use")
  }
  if "appendix" in slots{
    heading(numbering:none)[Appendix]
    set heading(numbering:"A.1", supplement:[Appendix])
    counter(heading).update(0)
    oni-run-in-headings(slots.appendix, levels: (3, 4))
  }
}
