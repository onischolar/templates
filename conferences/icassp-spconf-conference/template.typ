#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethical-compliance", "anonymous-ethical-compliance"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let mode=meta.at("paper_mode",default:"icassp")
  let alt=mode not in ("icassp","icip")
  let single=mode=="igarss-abstract"
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let a4=meta.at("a4",default:false)
  let wide=meta.at("wide_figures",default:false)
  let sw=if a4{210mm}else{8.5in}
  let sh=if a4{297mm}else{11in}
  let lm=1in - 6.2mm
  let width=178mm
  let height=229mm
  let setup=(width:sw,height:sh,margin:(left:lm,right:sw - lm - width,top:1in,bottom:sh - 1in - height),header:none,footer:none,numbering:none)
  set document(title:if meta.title in ("",none){ "Conference manuscript" }else{meta.title},author:authors.map(a=>a.name))
  set page(..setup,columns:if single{1}else{2})
  set columns(gutter:6mm)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1.")
  let titled(it)=context{
    let n=counter(heading).at(it.location())
    if it.numbering!=none and n.len()>0{[#numbering(it.numbering,..n)#h(.6em)#it.body]}else{it.body}
  }
  let up(c)={show regex("[a-z]+"):s=>upper(s.text);c}
  show heading:it=>block(width:100%,sticky:true,above:if it.depth==1{11pt}else{9pt},below:if it.depth==1{10pt}else{6pt},{
    set par(first-line-indent:0pt,justify:false,leading:2pt)
    if it.depth==1{align(center,text(weight:"bold",up(titled(it))))}
    else if it.depth==2{text(weight:"bold",titled(it))}
    else{text(style:"italic",titled(it))}
  })
  set math.equation(numbering:"(1)",number-align:end)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:"algorithm"):f=>{
    set block(above:5pt,below:5pt)
    show line:h=>block(above:3pt,below:3pt,h)
    f
  }
  show figure.where(kind:image):set figure(supplement:[Fig.],placement:if wide{top}else{none},scope:if wide{"parent"}else{"column"})
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context layout(s=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:2pt,justify:false)
    let mark=if it.numbering==none{[]}else{strong([#it.supplement #it.counter.display(it.numbering). ])}
    let cap=[#mark#it.body]
    if measure(cap,width:10000pt).width<=s.width{if it.kind==table{block(width:100%,sticky:true,align(center,cap))}else{align(center,cap)}}else{block(sticky:it.kind==table,width:100%,cap)}
  })
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt)
  show link:l=>{
    show regex("\\S{30,}"):m=>m.text.clusters().chunks(8).map(cs=>cs.join()).join(sym.zws)
    l
  }
  let unit(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup().join("; ")
  let units=authors.map(unit).dedup()
  let by-unit(u)=align(center,block(width:100%,{
    set text(size:12pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:0pt)
    let members=authors.filter(a=>unit(a)==u)
    text(style:"italic",members.map(a=>a.name).join(", ",last:" and "))
    if u!=""{v(12pt);u}
    let emails=members.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
    if emails.len()>0{linebreak();emails.map(e=>link("mailto:"+e,e)).join(", ")}
  }))
  let front={
    set par(justify:false,first-line-indent:0pt,leading:3pt)
    v(if mode.starts-with("igarss"){29pt}else if mode=="icip"{27pt}else{23pt})
    align(center,block(width:100%,below:14pt,text(size:if alt{12pt}else{14pt},weight:"bold",upper(meta.title))))
    if alt {
      if authors.len()>0{
        align(center,block(width:100%,below:12pt,text(size:12pt,style:"italic",authors.map(a=>a.name).join(", "))))
        for u in units.filter(x=>x!=""){align(center,block(width:100%,below:3pt,text(size:12pt,u)))}
        let emails=authors.map(a=>a.at("email",default:"")).filter(x=>x!="")
        if emails.len()>0{align(center,block(width:100%,below:3pt,text(size:10pt,emails.join(", "))))}
      }
    }else if mode=="icassp" and authors.len()>2{
      let named-units=units.filter(u=>u!="")
      if authors.len()>0{
        let byline=authors.map(a=>[#a.name#if unit(a)!=""{super(str(named-units.position(u=>u==unit(a))+1))}])
        align(center,block(width:100%,below:12pt,text(size:12pt,style:"italic",byline.join(", "))))
      }
      for (i,u) in named-units.enumerate(){
        align(center,block(width:100%,below:3pt,text(size:12pt)[#super(str(i+1)) #u]))
      }
      let emails=authors.map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
      if emails.len()>0{align(center,block(width:100%,below:3pt,text(size:10pt,emails.map(e=>link("mailto:"+e,e)).join(", "))))}
    }else{
      for row in units.chunks(2){
        if row.len()==1{by-unit(row.at(0))}else{grid(columns:(1fr,1fr),column-gutter:1in,..row.map(by-unit))}
      }
    }
    if units.len()>0{v(25pt)}else{v(15pt)}
  }
  if single{front}else{context{
    let measured=measure(front,width:width).height
    if measured>height - 50pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
    }
  }}
  if "abstract" in slots{
    if mode!="isbi-abstract"{block(width:100%,sticky:true,below:6pt,align(center,strong[ABSTRACT]))}
    block(breakable:true,{set par(first-line-indent:(amount:15pt,all:true));slots.abstract})
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:7pt,below:11pt,{
      set par(first-line-indent:(amount:15pt,all:true))
      [#strong[#emph[Index Terms]—] #meta.keywords_list.join(", ")]
    })
  }
  slots.body
  if "appendix" in slots {
    context {
      let original = counter(heading).get()
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        slots.appendix
      }
      counter(heading).update(original)
    }
  }
  if mode in ("icassp","icip","isbi","isbi-abstract") and slots.at("ethical-compliance",default:[])!=[]{
    heading[Compliance with Ethical Standards]
    slots.ethical-compliance
  }
  let ai=slots.at("ai-use",default:none)
  if (not blind and ("acknowledgements" in slots or "funding" in slots or "competing-interests" in slots)) or ai not in (none,[],[ ]){
    heading[Acknowledgments]
    if not blind and "acknowledgements" in slots{slots.acknowledgements}
    if not blind and "funding" in slots{if "acknowledgements" in slots{parbreak()};slots.funding}
    if not blind and "competing-interests" in slots{parbreak();slots.competing-interests}
    if ai not in (none,[],[ ]){parbreak();ai}
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    heading[References]
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:1pt)
  }
}
