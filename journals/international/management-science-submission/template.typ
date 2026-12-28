#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let surname(a)=a.name.split(" ").last()
  let author-mark=if people.len()>=4{surname(people.first())+" et al."}else{people.map(surname).join(", ",last:" and ")}
  let short=meta.at("running_title",default:"")
  let lead=if meta.at("double_spacing",default:false){14.3pt}else{8pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:1em,leading:lead,spacing:lead)
  let header-line(s,w)=context {
    let c=s.clusters()
    let n=calc.min(c.len(),120)
    let seg(k)=c.slice(0,k).join() + (if k < c.len(){"…"}else{""})
    while (n > 0 and measure(box(text(size:7pt,seg(n)))).width > w) { n -= 1 }
    text(size:7pt,seg(n))
  }
  let header=context{
    let n=counter(page).get().first()
    if n>1{
      let odd=calc.odd(n)
      set text(font:latin-serif,size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt)
      let title = if short != "" { short } else { meta.title }
      let first = if not named { strong[Authors' names not included for peer review] } else if people.len() > 0 {
        strong(header-line(author-mark + ": " + title, 6.2in))
      } else if short != "" { header-line(short, 6.2in) } else { [] }
      let second=[Article submitted to #emph[Management Science]]
      let folio=text(size:10pt,str(n))
      align(if odd{left}else{right},first)
      grid(columns:(1fr,1fr),align:(left,right),if odd{second}else{folio},if odd{folio}else{second})
      line(length:100%,stroke:.5pt)
    }
  }
  let footer=context{
    if counter(page).get().first()==1{align(center,text(size:10pt,counter(page).display("1")))}
  }
  set page(paper:"us-letter",margin:1in,header:header,footer:footer,header-ascent:35%,footer-descent:45%)
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:latin-sans,size:11pt,weight:"bold")
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    let lab=if c.numbering==none{[]}else{strong([#c.supplement #c.counter.display(c.numbering)])}
    block(sticky:c.kind == table,width:100%,[#lab #c.body])
  }
  set table(stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:(x:3pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set super(typographic:false,baseline:-2pt)
  show link:l=>{show regex("\\S{34,}"):v=>v.text.clusters().chunks(8).map(x=>x.join()).join(sym.zws);l}
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    align(right,text(font:latin-sans,size:15pt,weight:"bold",[MANAGEMENT SCIENCE]))
    v(2pt);line(length:100%,stroke:.7pt)
    block(above:21pt,below:8pt,text(font:latin-sans,size:20pt,weight:"bold",meta.title))
    if named{
      for a in people{
        block(above:5pt,below:2pt,text(font:latin-sans,size:11pt,weight:"bold",a.name))
        let m=a.at("email",default:"");let u=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup().join("; ")
        if u not in (none,"",[]) or m not in (none,"",[]){block(text(size:9pt,[#u#if u not in (none,"",[]) and m not in (none,"",[]){[, ]}#if m not in (none,"",[]){link("mailto:"+m,m)}]))}
      }
      if "author-note" in slots{slots.at("author-note")}
    }
    if "abstract" in slots or meta.keywords_list.len()>0 or (named and "funding" in slots){
      block(above:18pt,below:18pt,inset:(left:1.72in),{
        set text(size:11pt)
        set par(justify:true,first-line-indent:0pt,leading:lead)
        if "abstract" in slots{[#text(font:latin-sans,weight:"bold",[Abstract.]) #slots.abstract]}
        if named and "funding" in slots{block([#strong[Funding:] #slots.funding])}
        if meta.keywords_list.len()>0{block([#strong[Key words:] #meta.keywords_list.join(", ")])}
      })
    }
  }
  slots.body
  let section(label,k)=if k in slots{heading(numbering:none,label);slots.at(k)}
  if "appendix" in slots{
    heading(numbering:none)[Appendix]
    {
      set heading(numbering:"A.1.")
      set figure(numbering:n=>[A.#n])
      show figure.where(kind:table):set figure(numbering:n=>[A.#n])
      set math.equation(numbering:n=>[(A.#n)],number-align:right)
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      slots.appendix
    }
  }
  section([Data and code availability],"data-and-code-availability")
  if named{section([Acknowledgments],"acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]) or slots.at("bib_manual",default:none) not in (none,[]){
    heading(numbering:none)[References]
    if slots.at("bibliography",default:none) not in (none,[]){render-bib(slots.bibliography,size:11pt,leading:lead,entry-spacing:lead)}else{slots.at("bib_manual",default:none)}
  }
}
