#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:126.7pt,right:110pt,top:116pt,bottom:121pt),header-ascent:14pt,footer-descent:6pt,header:context{
    let n=counter(page).get().first()
    if n==1{
      pdf.artifact(text(size:7pt)[INTERNATIONAL JOURNAL OF #linebreak() NUMERICAL ANALYSIS AND MODELING])
    }else{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
      let fit=r.clusters()
      let short=if fit.len()>85{fit.slice(0,85).join("")+"…"}else{r}
      pdf.artifact(grid(columns:(1fr,9fr,1fr),align:(left,center,right),if calc.even(n){text(size:7pt,str(n))}else{[]},text(size:7pt,upper(short)),if calc.odd(n){text(size:7pt,str(n))}else{[]}))
    }
  },footer:context{if counter(page).get().first()==1{pdf.artifact(align(center,text(size:7pt,"1")))}})
  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:0pt,first-line-indent:12pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:10pt,weight:"bold")
  show heading.where(level:2):h=>context{strong([#numbering("1.1.",..counter(heading).at(h.location())) #h.body. ])}
  show heading.where(level:3):h=>context{emph([#numbering("1.1.",..counter(heading).at(h.location())) #h.body. ])}
  set math.equation(numbering:"(1)",number-align:left)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show figure.where(kind:"algorithm"):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:12pt)
  v(35pt)
  align(center,block(above:0pt,below:24pt,strong(text(size:10pt,upper(meta.title)))))
  if named and authors.len()>0{
    align(center,block(above:4pt,below:24pt,text(size:8pt,authors.map(a=>[#upper(a.name)#if a.at("corresponding",default:false){super("*")}]).join(", ",last:", and "))))
    if has(g("dedication")){align(center,emph(g("dedication")))}
  }
  if has(g("msc_primary")) or has(g("msc_secondary")){
    footnote(numbering:n=>[],[2000 #emph[Mathematics Subject Classification.] #if has(g("msc_primary")){g("msc_primary")}#if has(g("msc_secondary")){[#if has(g("msc_primary")){[, ]}#g("msc_secondary")]}.])
    counter(footnote).update(0)
  }
  if named and authors.any(a=>a.at("corresponding",default:false)){
    footnote(numbering:n=>[],[#super("*") Corresponding author.]);counter(footnote).update(0)
  }
  {
    if has(s("abstract")){block(width:100%,above:8pt,below:8pt,{set par(first-line-indent:0pt,leading:2pt,spacing:2pt);text(size:8pt,[*Abstract.* #s("abstract")])})}
    if meta.keywords_list.len()>0{block(width:100%,above:5pt,below:10pt,{set par(first-line-indent:0pt);text(size:8pt,[*Key words and phrases.* #(meta.keywords_list.join(", ")+".")])})}
    oni-run-in-headings(s("body"),levels:range(2,11))
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(sticky:true,above:10pt,below:6pt,strong([Appendix #numbering("A",n.first()). #h.body]))
      }
      show heading.where(level:2):h=>context{strong([#numbering("A.1.",..counter(heading).at(h.location())) #h.body. ])}
      show heading.where(level:3):h=>context{emph([#numbering("A.1.",..counter(heading).at(h.location())) #h.body. ])}
      let nodes=s("appendix").at("children",default:(s("appendix"),))
      let groups=()
      let current=()
      for n in nodes{
        if n.func()==heading and n.depth==1 and current.len()>0{groups.push(current);current=()}
        current.push(n)
      }
      if current.len()>0{groups.push(current)}
      let number=0
      for group in groups{
        if group.first().func()==heading and group.first().depth==1{number+=1}
        let letter=numbering("A",calc.max(1,number))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          show figure.where(kind:image):set figure(numbering:n=>[#letter.#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter.#n])
          set math.equation(numbering:n=>[(#letter.#n)])
          oni-run-in-headings(group.join(),levels:range(2,11))
        }
      }
    }
    if named{
      head([Acknowledgments],s("acknowledgements"))
      head([Funding],s("funding"))
      head([Author contributions],s("author-contributions"))
    }
    head([Data availability],safe("data-availability"))
    head([Competing interests],safe("competing-interests"))
    head([Declaration of generative AI use in the writing process],safe("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
    head([Supplementary material],s("supplementary"))
  }
  if named {
    for a in authors{
      block(above:5pt,text(size:8pt,[#a.name
        #if has(units(a)){[, #units(a).join("; ")]}
        #if a.at("corresponding",default:false){[ (corresponding author)]}
        #for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){linebreak();v}}
      ]))
    }
    s("author-note")
  }
}
