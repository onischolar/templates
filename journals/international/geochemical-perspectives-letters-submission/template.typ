#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k=="data-availability" {"data-availability-blind"}else{k},default:none)
  let has(x)=x not in (none, [], [ ], "")
  let mode=meta.at("document_mode",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let sec(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular")
  show heading:set block(above:15.6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false,leading:1.8pt,spacing:5pt,first-line-indent:0pt)
  show figure.caption:set text(size:12pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:1.8pt,spacing:4pt)
  set math.equation(numbering:"1",supplement:[Eq.])
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if mode in ("manuscript","complete") and meta.at("line_numbers",default:true)
  show selector(figure).or(footnote.entry):set par.line(numbering:none)
  let title(size:14pt,short:false)={
    if has(meta.title){block(width:100%,below:10pt,text(size:size,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,below:6pt,text(size:if short{14pt}else{12pt},authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(a.present_address)}]).join(", ")))
      if not short{
        for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
        for a in authors.filter(a=>a.at("corresponding",default:false)){if has(a.at("email",default:"")){[*Correspondence:* #link("mailto:"+a.email,a.email)];parbreak()}}
      }
    }
  }
  let refs(titled:true)=if has(s("bibliography")) or has(s("bib_manual")){
    if titled{heading(numbering:none)[References]}
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  let supp()={
    set page(paper:"a4",margin:12.7mm,numbering:"1")
    set par.line(numbering:none)
    set text(size:11pt)
    set par(leading:3pt,spacing:8pt,justify:true)
    show heading.where(level:1):set text(size:14pt,weight:"bold",style:"italic")
    show heading.where(level:2):set text(size:11pt,weight:"bold",style:"normal")
    show heading.where(level:3):set text(size:11pt,weight:"bold",style:"italic")
    show figure.caption:set text(size:11pt)
    title(size:18pt,short:true)
    heading(numbering:none)[Supplementary Information]
    if has(s("supplementary-contents")){[The Supplementary Information includes:];parbreak();s("supplementary-contents");parbreak()}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S-1")
    set math.equation(numbering:"S-1",supplement:[Eq.])
    if has(s("appendix")){s("appendix");parbreak()}
    if has(s("supplementary")){s("supplementary");parbreak()}
    if has(s("supplementary-references")) or (mode=="supplement" and (has(s("bibliography")) or has(s("bib_manual")))){
      heading(numbering:none)[Supplementary Information References]
      if has(s("supplementary-references")){s("supplementary-references");parbreak()}
      if mode=="supplement"{refs(titled:false)}
    }
  }
  if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{
    set page(width:100mm,height:60mm,margin:1mm,numbering:none,header:none,footer:none)
    show figure:f=>f.body
    if has(s("graphical-abstract")){align(center+horizon,s("graphical-abstract"))}
  }else if mode=="cover-letter"{
    title()
    sec("cover-letter",[Cover Letter])
    sec("suggested-editors",[Suggested Editors])
    sec("suggested-reviewers",[Suggested Reviewers])
  }else{
    title()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    if has(s("body")){s("body");parbreak()}
    if named{
      sec("author-contributions",[Author Contributions])
      sec("funding",[Funding])
      sec("competing-interests",[Competing Interests])
      sec("acknowledgements",[Acknowledgements])
    }
    sec("data-availability",[Data Availability])
    refs()
    sec("tables",[Tables])
    sec("figure-legends",[Figure Legends])
    sec("figures",[Figures])
    if has(s("graphical-abstract")) and mode!="complete"{[The graphical abstract is supplied separately.];parbreak()}
    if ("appendix","supplementary","supplementary-contents","supplementary-references").any(k=>has(s(k))){
      if mode=="complete"{pagebreak(weak:true);supp()}
      else{[Supplementary Information is supplied separately.];parbreak()}
    }
    if named and mode!="complete" and ("cover-letter","suggested-editors","suggested-reviewers").any(k=>has(s(k))){[Cover letter and reviewer suggestions are supplied separately.];parbreak()}
    if mode=="complete"{
      if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical Abstract])}
      if named{sec("cover-letter",[Cover Letter]);sec("suggested-editors",[Suggested Editors]);sec("suggested-reviewers",[Suggested Reviewers])}
    }
  }
}
