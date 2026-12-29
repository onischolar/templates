#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:if meta.at("body_font",default:"times")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:8pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong([#a.name#if a.at("corresponding",default:false){super("*")}]))
      for v in (a.affiliation_list.map(u=>u.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
    }
    section("correspondence",[Correspondence])
  }
  let declarations()=if named{
    section("acknowledgements",[Acknowledgments])
    section("author-contributions",[Author Contributions])
    heading(numbering:none)[Statements and Declarations]
    for (t,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,t)
      if has(s(k)){s(k)}else{[Not applicable]}
      parbreak()
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[\ #h.body]}])))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="title"{title();identity();declarations();return}
  if mode=="cover"{title();if named{identity();section("contribution-statement",[Contribution Statement]);section("cover-letter",[Cover Letter])};return}
  if mode=="supplement"{title();section("supplement",[Supplemental Material]);refs();return}
  title()
  identity()
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  s("body")
  if has(s("figures")){s("figures");parbreak()}
  if has(s("tables")){s("tables");parbreak()}
  if named{declarations()}
  refs()
  appendix()
  if mode=="complete"{section("supplement",[Supplemental Material]);if named{section("contribution-statement",[Contribution Statement]);section("cover-letter",[Cover Letter])}}
}
