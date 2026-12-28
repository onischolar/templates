#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let sans=("Arial",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let year=g("conference_year",d:"2027")
  let edition=if has(g("conference_edition")){g("conference_edition")}else if year=="2027"{"42nd"}else{""}
  let details=if has(g("conference_details")){g("conference_details")}else if year=="2027"{"28 June–2 July 2027, Bari, Italy"}else{""}
  let theme=if has(g("conference_theme")){g("conference_theme")}else if year=="2027"{[Driving Change Management in the Era of Digital Water and Global#linebreak()Transitions]}else{""}
  let editors=if has(g("proceedings_editors")){g("proceedings_editors")}else if year=="2027"{"Orazio Giustolisi & Michele Mossa"}else{""}
  let isbn=if has(g("proceedings_isbn")){g("proceedings_isbn")}else if year=="2027"{"978-90-837738-0-3"}else{""}
  let blue=rgb("#2e74b5")
  let congress=[Proceedings of the #if has(edition){[#edition ]}IAHR World Congress]
  let subsequent()=context{
    if here().page()>1{
      move(dy:11.85pt,block(width:100%,{
        set text(font:sans,size:9pt,top-edge:1em,bottom-edge:0pt)
        set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
        congress
        if has(details){linebreak();details}
        v(15.05pt)
        line(length:100%,stroke:1pt+blue)
      }))
    }
  }
  let footer=move(dy:-7.9pt,block(width:100%,{
    set text(font:sans,size:8pt,fill:blue)
    align(left,[\#iahrProceedings \#iahrWorldCongress])
    place(top+right,[iahr.org])
  }))
  set page(paper:"a4",margin:(left:56.7pt,right:51.05pt,top:79.4pt,bottom:39.7pt),header:subsequent(),footer:footer,numbering:none,header-ascent:22pt,footer-descent:9pt)
  set text(font:sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:4pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:8pt,below:4pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    text(size:10pt,weight:"bold",if it.level==1{upper(it.body)}else{it.body})
  })
  set math.equation(numbering:"[1]",supplement:[Eq.])
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show:oni-academic-defaults
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  // First-page heading uses the actual conference's logo only for that edition.
  let masthead=block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    set text(font:sans,size:9pt,top-edge:1em,bottom-edge:0pt)
    grid(columns:(147.3pt,1fr),column-gutter:0pt,align:top+left,
      if year=="2027"{move(dx:5.4pt,image("iahr-logo.jpg",width:135.15pt,alt:"42nd IAHR World Congress, Bari, Italy 2027"))}else{text(size:14pt,weight:"bold",fill:blue,[IAHR #year])},
      {
        congress
        if has(theme){linebreak();text(style:"italic",fill:blue,theme)}
        if has(details){linebreak();details}
        if has(editors){linebreak();text(style:"italic",[Edited by #editors])}
        linebreak()
        [ISSN: 2521-7119#if has(isbn){[ | ISBN: #isbn]}#if has(g("paper_doi")){[ | doi: #g("paper_doi")]}]
        if has(g("submission_theme")){linebreak();text(style:"italic",[Theme: #g("submission_theme")])}
        linebreak()
        text(size:8pt,fill:blue,[©#year IAHR – International Association for Hydro-Environment Engineering and Research])
      }
    )
    v(1.85pt)
    line(length:100%,stroke:1pt+blue)
  })
  // Reserve its measured height instead of allowing a long theme or editors line to overlap the title.
  context{
    let h=measure(masthead,width:210mm - 56.7pt - 51.05pt).height
    place(top+left,dy:-45.4pt,masthead)
    v(calc.max(56.4pt,h - 45.4pt + 16pt))
  }
  if has(meta.title){block(width:100%,below:20pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let keys(a)=if units(a).len()>0{units(a)}else if has(a.at("email",default:"")){(a.at("email",default:""),)}else{()}
  let unique=authors.map(keys).flatten().dedup()
  if authors.len()>0{
    block(width:100%,below:5pt,{
      set par(first-line-indent:0pt,justify:false,leading:1.3pt,spacing:1.3pt)
      align(center,{
        for (i,a) in authors.enumerate(){
          if i>0{if i==authors.len()-1{[ & ]}else{[, ]}}
          a.name
          if keys(a).len()>0{super([(#str(i+1))])}
        }
      })
      if unique.len()>0{v(9pt)}
      for u in unique{
        let numbers=authors.enumerate().filter(((i,a))=>keys(a).contains(u)).map(((i,a))=>str(i+1))
        let emails=authors.filter(a=>keys(a).contains(u)).map(a=>a.at("email",default:"")).filter(x=>has(x) and x!=u).dedup()
        align(center,text(size:8pt,[#super([(#numbers.join(","))]) #u#if emails.len()>0{linebreak();emails.join(", ")}]))
      }
    })
  }
  if has(s("abstract")){
    block(width:100%,above:5pt,below:8pt,sticky:true,align(center,text(size:10pt,weight:"bold",[ABSTRACT])))
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  s("body");s("tables");s("figures")
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):set heading(numbering:n=>letter)
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:4pt,sticky:true,align(left,text(size:10pt,weight:"bold",[Appendix #letter. #it.body])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
}
