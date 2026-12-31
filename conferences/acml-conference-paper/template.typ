#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let blind=meta.is_blind
  let output=g("export_file",d:"paper")
  let supplement=output=="supplement"
  let au=if blind{()}else{meta.authors}
  let names=au.map(a=>a.name)
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  let volume=g("proceedings_volume")
  let year=g("publication_year")
  let event=g("event_name",d:"ACML")
  let head=context if here().page()==1{
    set text(size:8pt)
    grid(columns:(1fr,auto),
      [Proceedings of Machine Learning Research#if has(volume){[ #volume]}#if has(year){[, #year]}],event)
  }else{
    set text(size:10pt)
    align(center,smallcaps(if calc.odd(here().page()){g("short_title",d:meta.title)}else{au.map(a=>a.name.split(" ").last()).join(" ")}))
  }
  let foot=context if here().page()==1 and not blind and not supplement{
    if has(g("copyright_line")){text(size:8pt,g("copyright_line"))}
    else if has(year) and names.len()>0{text(size:8pt,[© #year #names.join(", ",last:" & ").])}
  }
  set page(paper:"us-letter",margin:(x:90pt,top:90pt,bottom:90pt),header:head,header-ascent:32pt,footer:foot,footer-descent:18pt,numbering:none)
  set text(font:("Latin Modern Roman",)+latin-serif,size:10.9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:17pt,all:false),leading:2.65pt,spacing:2.65pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10.9pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,leading:2.65pt)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:(x:2pt,y:3pt),align:left+top)
  show table:set par(first-line-indent:0pt,leading:2.65pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  block(width:100%,below:20pt,sticky:true,align(center,text(size:14.35pt,weight:"bold",meta.title)))
  if not supplement{
    for unit in au.map(units).dedup(){
      let group=au.filter(a=>units(a)==unit)
      block(width:100%,below:6pt,{
        set par(first-line-indent:0pt,leading:2.65pt,justify:false)
        for a in group{
          grid(columns:(1fr,auto),column-gutter:8pt,strong(a.name),text(size:10pt,smallcaps(a.at("email",default:""))))
        }
        for u in unit{text(size:10pt,style:"italic",u);parbreak()}
      })
    }
    if has(g("editors")){block(width:100%,below:12pt,text(size:10pt,[*Editors:* #g("editors")]))}
    if has(s("abstract")){
      block(width:100%,above:6pt,below:12pt,{
        align(center,text(size:12pt,weight:"bold")[Abstract])
        block(inset:(x:20pt),{
          set text(size:10pt)
          set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
          s("abstract")
          if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join("; ")]}
        })
      })
    }else if meta.keywords_list.len()>0{block(width:100%,inset:(x:20pt),[*Keywords:* #meta.keywords_list.join("; ")])}
    slots.body
    if (not blind and has(s("acknowledgements"))) or has(s("ai-use")){
      heading(numbering:none)[Acknowledgements]
      if has(s("ai-use")){s("ai-use")}
      if not blind and has(s("acknowledgements")){s("acknowledgements")}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.9pt,leading:2.65pt,entry-spacing:2.65pt,hanging-indent:20pt)}
    else{s("bib_manual")}
  }
  if not supplement{refs()}
  if not supplement and has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    s("appendix")
  }
  if output=="paper" and has(s("supplementary")){
    block(width:100%,above:6pt,text(style:"italic")[Supplementary material is uploaded separately. Select Separate supplement to export it, or Complete checking copy to inspect it.])
  }
  if output in ("supplement","complete") and has(s("supplementary")){
    heading(numbering:none)[Supplementary material]
    s("supplementary")
  }
  if supplement{refs()}
}
