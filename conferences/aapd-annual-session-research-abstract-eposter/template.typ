#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let part=g("output",d:"poster")
  let poster=part=="poster"
  let abstract-only=part=="abstract"
  let case-report=g("abstract_type",d:"research")=="case"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:if poster{16in}else{8.5in},height:if poster{9in}else{11in},margin:if poster{(x:.45in,y:.38in)}else{1in},columns:if poster{if case-report{2}else{3}}else{1},numbering:none)
  set text(font:latin-sans,size:if poster{18pt}else{12pt},lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(leading:if poster{4pt}else{3.6pt},spacing:if poster{8pt}else{7pt},first-line-indent:0pt,justify:false)
  show heading:set text(size:if poster{22pt}else{12pt},weight:"bold")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:if poster{20pt}else{12pt},style:if poster{"normal"}else{"italic"})
  show heading.where(level:3):set text(size:if poster{19pt}else{12pt},style:if poster{"normal"}else{"italic"})
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:if poster{18pt}else{12pt},weight:"regular",style:"italic")
  set heading(numbering:none)
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:if poster{13pt}else{11pt})
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:if poster{14pt}else{10pt},style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let author-list=if named and abstract-only and has(g("abstract_authors")){g("abstract_authors")}else{authors.map(a=>a.name).join(", ")}
  let units=authors.map(unit).flatten().dedup()
  let title-block={
    if has(meta.title){block(width:100%,sticky:true,below:if poster{8pt}else{10pt},text(size:if poster{30pt}else{12pt},weight:if poster{"bold"}else{"regular"},meta.title))}
    if has(author-list){block(width:100%,below:3pt,text(size:if poster{19pt}else{12pt},author-list))}
    if units.len()>0{block(width:100%,text(size:if poster{16pt}else{12pt},units.join("; ")))}
    if poster and meta.keywords_list.len()>0{
      block(width:100%,above:4pt,text(size:14pt,[Keywords: #meta.keywords_list.join("; ")]))
    }
    if poster{line(length:100%,stroke:.8pt);v(6pt)}
  }
  if poster{
    place(top,scope:"parent",float:true,align(center,title-block),clearance:12pt)
  }else{title-block}
  if named and has(s("funding")){
    if abstract-only{block(width:100%,above:3pt,below:8pt,text(size:10pt,style:"italic",s("funding")))}
    else{section("funding",[Funding])}
  }
  let inline-section(k,l)=if has(s(k)){[#l: #s(k)];parbreak()}
  let scientific-text()={
    if case-report{
      if abstract-only{
        inline-section("introduction",[Introduction])
        inline-section("case-report",[Case Report])
      }else{
        section("introduction",[Introduction])
        if poster and has(s("introduction")) and has(s("case-report")){colbreak(weak:true)}
        section("case-report",[Case Report])
      }
    }else{
      if abstract-only{
        inline-section("purpose",[Purpose])
        inline-section("methods",[Methods])
        inline-section("results",[Results])
        inline-section("conclusions",[Conclusions])
      }else{
        section("purpose",[Purpose])
        section("methods",[Methods])
        let structured=has(s("purpose")) and has(s("methods")) and has(s("results")) and has(s("conclusions"))
        if poster and structured{colbreak(weak:true)}
        section("results",[Results])
        if poster and structured{colbreak(weak:true)}
        section("conclusions",[Conclusions])
      }
    }
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("body")){s("body");parbreak()}
  }
  if abstract-only{
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let parts=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
        block(width:100%,above:5pt,below:5pt,[#f.supplement #n — not part of the online abstract. See the complete checking copy and ePoster.])
      }
      show table:t=>pdf.artifact(notice[Tables are not part of the online abstract. See the complete checking copy and ePoster.])
      scientific-text()
    }
    if g("first_choice",d:false){block[First Choice for Presentation]}
    let extra=(
      has(s("figures")) or has(s("tables")) or has(s("bibliography")) or has(s("bib_manual"))
      or has(s("appendix")) or has(s("supplementary")) or meta.keywords_list.len()>0
      or (named and (has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
      or (case-report and (has(s("purpose")) or has(s("methods")) or has(s("results")) or has(s("conclusions"))))
      or (not case-report and (has(s("introduction")) or has(s("case-report"))))
    )
    if extra{heading[Checking notes (not part of abstract)]}
    if meta.keywords_list.len()>0{notice[Keywords are retained in the complete checking copy and ePoster.]}
    if has(s("figures")) or has(s("tables")){notice[The figures and tables are retained in the complete checking copy and ePoster, not the online abstract.]}
    if has(s("bibliography")) or has(s("bib_manual")){notice[The reference list is in the complete checking copy and ePoster.]}
    if has(s("appendix")) or has(s("supplementary")){notice[Additional material appears in the complete checking copy and ePoster.]}
    if named and (has(s("acknowledgements")) or has(s("competing-interests"))){notice[Acknowledgements and disclosure details are in the complete checking copy and ePoster.]}
    if not named and has(s("competing-interests-blind")){notice[The disclosure details are in the complete checking copy and ePoster.]}
    if case-report and (has(s("purpose")) or has(s("methods")) or has(s("results")) or has(s("conclusions"))){
      notice[The structured research sections are retained in the complete checking copy.]
    }
    if not case-report and (has(s("introduction")) or has(s("case-report"))){
      notice[The case report sections are retained in the complete checking copy.]
    }
  }else{
    scientific-text()
    if case-report{
      section("purpose",[Purpose])
      section("methods",[Methods])
      section("results",[Results])
      section("conclusions",[Conclusions])
    }else{
      section("introduction",[Introduction])
      section("case-report",[Case Report])
    }
    if has(s("figures")){s("figures");parbreak()}
    if has(s("tables")){s("tables");parbreak()}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:if poster{13pt}else{12pt},leading:3pt,entry-spacing:4pt,hanging-indent:0pt)}
      else{text(size:if poster{13pt}else{12pt},s("bib_manual"))}
    }
    if named{section("acknowledgements",[Acknowledgements])}
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading[Disclosures];disclosure;parbreak()}
    if not poster{
      notice[The online research abstract has a 250-word structured limit (150 words for case or unstructured abstracts). Use the separate online abstract option for that text. The ePoster PDF must be one 16:9 slide.]
      let category=g("presentation")
      field([Poster category:],if category=="poster"{"Poster presentation only"}else if category=="competition"{"Poster competition"}else if category=="rra"{"Resident Research Award"}else if category=="both"{"Poster competition and RRA"}else{category})
      if named{field([Presenting author:],g("presenter"))}
      if g("first_choice",d:false){block[First Choice for Presentation]}
      if named{field([Abstract author names:],g("abstract_authors"))}
      if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    }
    if has(s("appendix")){
      let material=s("appendix")
      let nodes=material.at("children",default:(material,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      counter(heading).update(0)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:"Appendix")
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:10pt,below:5pt,strong([Appendix #letter. #h.body]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading[Appendix]}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    section("supplementary",[Supplementary material])
    if poster{
      context {
        if counter(page).get().first()>1{
          notice[This ePoster draft exceeds the required single-slide limit. Revise the poster content before submission; the complete checking copy retains the full manuscript.]
        }
      }
    }
  }
}
