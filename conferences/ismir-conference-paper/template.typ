#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics", "anonymous-ethics"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in ("",none,[],[ ])
  let blind=meta.is_blind
  let output=g("export_file",d:"paper")
  let supplement=output=="supplement"
  let au=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",columns:2,margin:(x:19mm,top:20mm,bottom:25mm),header:none,footer:none,numbering:none)
  set columns(gutter:8mm)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.15pt,spacing:2.15pt,first-line-indent:(amount:12pt,all:false))
  set heading(numbering:(..ns)=>numbering(if ns.pos().len()==1{"1."}else{"1.1"},..ns.pos()))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>context block(width:100%,sticky:true,align(center,[#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}#upper(h.body)]))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure(gap:12pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.15pt)
  show table:set par(first-line-indent:0pt,leading:2.15pt)
  set table(inset:(x:3pt,y:2.5pt),align:center)
  show footnote.entry:set text(size:8pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[Eqn])
  let head=block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,text(size:14.35pt,weight:"bold",upper(meta.title)))
    v(20pt)
    if blind{
      align(center,block({strong(text(size:12pt)[Anonymous Authors]);linebreak();[Anonymous Affiliations];linebreak();text("anonymous@ismir.net")}))
    } else {
      for us in au.map(units).dedup(){
        let people=au.filter(a=>units(a)==us)
        block(width:100%,align(center,{
          text(size:12pt,weight:"bold",people.map(a=>a.name).join(", "))
          for u in us{linebreak();u}
          let emails=people.map(a=>a.at("email",default:"")).filter(has)
          if emails.len()>0{linebreak();emails.join(", ")}
        }))
      }
    }
    v(32pt)
  })
  place(top,scope:"parent",float:true,clearance:6pt,head)
  set par.line(numbering:"1",numbering-scope:"document",number-align:left,number-clearance:3pt) if blind and not supplement and g("line_numbers",d:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  if not supplement{
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
    if blind {
      place(bottom,float:true,clearance:5pt,block(width:100%,{
        set par.line(numbering:none)
        set text(size:8pt)
        line(length:28mm,stroke:.4pt)
        [© Anonymous Authors. Licensed under a Creative Commons Attribution 4.0 International License (CC BY 4.0). Attribution: Anonymous Authors, “#meta.title,” submitted to ISMIR.]
      }))
    } else if has(g("copyright_notice")){
      place(bottom,float:true,clearance:5pt,block(width:100%,{
        set text(size:8pt)
        line(length:28mm,stroke:.4pt)
        g("copyright_notice")
      }))
    }
    slots.body
    if has(s("ethics")){heading[Ethics Statement];s("ethics")}
    if has(s("reproducibility")){heading[Reproducibility Statement];s("reproducibility")}
    if has(s("ai-use")){heading[AI Usage Statement];s("ai-use")}
    if not blind and has(s("acknowledgements")){heading[Acknowledgments];s("acknowledgements")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.15pt,entry-spacing:2.15pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  if not supplement{refs()}
  let extra=has(s("appendix")) or has(s("supplementary"))
  if output=="paper" and extra{
    block(width:100%,above:6pt,text(style:"italic")[The appendix or supplementary material is not part of the ISMIR submission PDF. Inspect it with Complete checking copy, or export the separate supplement; ISMIR discourages PDF supplements.])
  } else if output in ("supplement","complete") and extra{
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1.",supplement:[Appendix])
      s("appendix")
    }
    if has(s("supplementary")){heading(numbering:none)[Supplementary Material];s("supplementary")}
  }
  if supplement{refs()}
}
