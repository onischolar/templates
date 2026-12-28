#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",binding:left,margin:(top:1.25in,bottom:.75in,inside:1.25in,outside:.75in),columns:2,header:context{
    let odd=calc.odd(counter(page).get().first())
    align(if odd{right}else{left},text(font:("Times New Roman",)+latin-serif,size:10pt,weight:"bold",[#g("conference_name",d:"SPWLA Annual Logging Symposium")#if has(g("conference_dates")){[, #g("conference_dates")]}]))
  },header-ascent:44pt,footer:context{
    block(width:100%,align(center,text(size:10pt,counter(page).display())))
  },footer-descent:8pt)
  set columns(gutter:.25in)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:12pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:12pt,below:12pt,text(size:10pt,weight:"bold",upper(it.body)))
  show heading.where(level:2):it=>block(width:100%,sticky:true,above:12pt,below:2pt,text(size:10pt,weight:"bold",it.body))
  show heading.where(level:3):it=>text(size:10pt,style:"italic",weight:"regular",[#it.body. ])
  show heading.where(level:4):it=>text(size:10pt,style:"italic",weight:"regular",[#it.body. ])
  show heading.where(level:5):it=>text(size:10pt,style:"italic",weight:"regular",[#it.body. ])
  show heading.where(level:6):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:7):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:8):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:9):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[—])
  set figure(gap:6pt)
  show figure.caption:set text(font:("Arial",)+latin-sans,size:8pt,weight:"bold")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set align(left)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let front()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    set align(center)
    v(11pt)
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",upper(meta.title)));v(12pt)}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      let groups=authors.map(unit).dedup()
      for u in groups{
        block(width:100%,[#authors.filter(a=>unit(a)==u).map(a=>a.name).join(", ")#if u.len()>0{[, #u.join("; ")]}])
      }
    }
  })
  place(top,scope:"parent",float:true,clearance:12pt,front())
  if has(s("body")) or has(s("abstract")){
    block(width:100%,below:8pt,{
      set text(size:7pt)
      set par(first-line-indent:0pt,leading:1.05pt,spacing:1.05pt)
      [Copyright#if has(g("copyright_year")){[ #g("copyright_year"),]} held jointly by the Society of Petrophysicists and Well Log Analysts (SPWLA) and the submitting authors.]
      if has(g("conference_dates")) or has(g("conference_location")){
        linebreak()
        [This paper was prepared for presentation at the #g("conference_name",d:"SPWLA Annual Logging Symposium")#if has(g("conference_location")){[ held in #g("conference_location")]}#if has(g("conference_dates")){[, #g("conference_dates")]}.]
      }
    })
  }
  if has(s("abstract")){heading(numbering:none)[ABSTRACT];s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if ("nomenclature","abbreviations","symbols").any(k=>has(s(k))){
    heading(numbering:none)[NOMENCLATURE]
    s("nomenclature")
    if has(s("abbreviations")){block(width:100%,sticky:true,strong[Abbreviations]);s("abbreviations")}
    if has(s("symbols")){block(width:100%,sticky:true,strong[Symbols]);s("symbols")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  if named{sec("author-bio",[ABOUT THE AUTHORS])}
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:12pt,sticky:true,text(size:10pt,weight:"bold",[APPENDIX #letter. #upper(it.body)]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        oni-run-in-headings(parts.slice(start,end).join(),levels:(3,4,5))
      }
    }
  }
  s("tables");s("figures")
  sec("supplementary",[Supplementary material])
}
