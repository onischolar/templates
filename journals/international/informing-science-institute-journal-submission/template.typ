#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ink=("Garamond",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.25in,y:1in),numbering:"1",number-align:bottom+right)
  set text(font:ink,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.65pt,spacing:7.65pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(width:100%,sticky:true,above:3pt,below:3pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(width:100%,above:12pt,below:6pt,stroke:(bottom:.5pt),inset:(bottom:2pt))
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(size:14pt,style:"italic")
  show heading.where(level:2):set block(above:6pt,below:3pt)
  show heading.where(level:2):smallcaps
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):h=>strong([#h.body. ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)")
  let inline-notes=mode!="complete"
  show footnote:f=>if inline-notes{[(Note: #f.body)]}else{f}
  show footnote.entry:e=>if not inline-notes{e}
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,text(size:16pt,weight:"bold",smallcaps(meta.title))))}
  let section(label,k)=if available(k){heading(numbering:none,label);s(k);parbreak()}
  let authors-front()=if named{
    let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).join("; ")
    let rows=authors.map(a=>(([#strong(a.name)#if a.at("corresponding",default:false){super("*")}],aff(a),a.at("email",default:"")))).flatten()
    if rows.len()>0{grid(columns:(1fr,1.4fr,1.2fr),column-gutter:8pt,row-gutter:4pt,..rows);if authors.any(a=>a.at("corresponding",default:false)){block([#text("*") Corresponding author])}}
  }
  let abstract-fields=(("Aim/Purpose","abstract-purpose"),("Background","abstract-background"),("Methodology","abstract-methods"),("Contribution","abstract-contribution"),("Findings","abstract-findings"),("Recommendations for Practitioners","abstract-practitioners"),("Recommendations for Researchers","abstract-researchers"),("Impact on Society","abstract-impact"),("Future Research","abstract-future"))
  let abstract()=if available("abstract") or abstract-fields.any(p=>available(p.at(1))) or meta.keywords_list.len()>0{
    heading(numbering:none)[Abstract]
    if available("abstract"){s("abstract");parbreak()}
    let cells=abstract-fields.map(p=>(strong(p.at(0)),if available(p.at(1)){s(p.at(1))}else{[NA]})).flatten()
    let keys=if meta.keywords_list.len()>0{meta.keywords_list.join(", ")}else{[]}
    // A two-column label/value layout, keeping every actual slot and the required NA rows.
    grid(columns:(1.4in,1fr),column-gutter:10pt,row-gutter:4pt,align:left+top,..cells,strong[Keywords],keys)
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:6pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let body=s("appendix")
    let parts=if body.has("children"){body.children}else{(body,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(parts.slice(start,stop).join(),levels:(4,))
      }
    }
  }
  if mode=="cover"{title();if named{authors-front();section("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();section("Supplementary material","supplement");if available("supplement"){refs()}}
  else{
    title()
    authors-front()
    abstract()
    if available("body"){oni-run-in-headings(s("body"),levels:(4,))}
    s("tables")
    s("figures")
    if named{
      for (label,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Ethics statement","ethics"),("Data availability","data-availability"),("Author contributions","author-contributions"),("AI use disclosure","ai-declaration")){section(label,k)}
    }
    refs()
    appendix()
    if named{section("Authors","author-biography")}
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}}
    else{if available("supplement"){block([Supplementary material is supplied in a separate file.])}}
  }
}
