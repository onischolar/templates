#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let face=("Arial",)+latin-sans
  set page(paper:"a4",margin:(x:25mm,y:20mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:2):set block(above:6pt,below:6pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set block(above:6pt,below:0pt)
  show heading.where(level:4):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,style:"italic",weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show footnote.entry:set text(size:10pt)
  let front={
  if has(meta.title){block(width:100%,above:18pt,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    v(27.6pt)
    block(width:100%,below:13.8pt,align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all-units.position(z=>z==u)+1)).join(","))}]).join(", ")))
    for (i,u) in all-units.enumerate(){
      let aa=authors.filter(a=>units(a).contains(u))
      let oo=aa.map(a=>a.at("orcid",default:"")).filter(has).dedup()
      block(width:100%,below:1.8pt,align(center,[#super(numbering("a",i+1))#u#if oo.len()>0{[, #oo.join(", ")]}]))
    }
    for a in authors.filter(a=>units(a).len()==0){if has(a.at("orcid",default:"")){block(width:100%,align(center,a.orcid))}}
    v(13.8pt)
  }else if not named{v(110.4pt)}
  if has(m("conference_tracks")){block(width:100%,below:3pt,[Conference tracks: #m("conference_tracks")])}
  if meta.keywords_list.len()>0{block(width:100%,below:13.8pt,[Keywords: #meta.keywords_list.join(", ")])}
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
  }
  let later=("body","figures","tables","conclusion","acknowledgements","funding","ai-use","bibliography","bib_manual","appendix","supplementary").any(k=>has(s(k)))
  context {
    let hh=measure(front,width:160mm).height
    front
    if later and has(s("abstract")) and hh<=257mm {pagebreak(weak:true)}
  }
  if later {
    let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
    s("body")
    s("figures")
    s("tables")
    sec("conclusion",[Conclusions])
    if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
    heading(numbering:none)[AI Statement]
    if has(s("ai-use")){s("ai-use")}
    else if m("ai_use")=="no"{[The author(s) did not use any AI tools during the preparation of this work.]}
    else if m("ai_use")=="yes" and has(m("ai_tool")) and has(m("ai_purpose")){
      [During the preparation of this work, the author(s) used #m("ai_tool") to #m("ai_purpose"). The author(s) subsequently reviewed and edited the resulting content as needed. Full responsibility for the content of this publication remains with the author(s).]
    }else{[AI statement not yet supplied. Complete the AI-use statement before submission.]}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7.5pt,hanging-indent:0.5in)}
      else{s("bib_manual")}
    }
    let appendices()=if has(s("appendix")){
      let mat=s("appendix")
      let pieces=mat.at("children",default:(mat,))
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
          if cuts.len()==0{heading(level:1)[Appendix]}
          pieces.slice(start,end).join()
        }
      }
    }
    if has(s("appendix")){
      heading(numbering:none)[Appendices]
      appendices()
    }
    sec("supplementary",[Supplementary material])
  }
}
