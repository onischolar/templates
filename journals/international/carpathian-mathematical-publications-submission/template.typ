#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:25.4mm,right:19.6mm,top:20.6mm,bottom:36.7mm),header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if calc.odd(n){if has(g("short_title")){g("short_title")}else{meta.title}}else{if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}}
      pdf.artifact(grid(columns:(1fr,3fr,1fr),align:(left,center,right),if calc.even(n){str(n)}else{[]},text(size:10pt,smallcaps(r)),if calc.odd(n){str(n)}else{[]}))
    }
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:18pt,leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14.4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:4):it=>[#strong(it.body). #h(0.3em)]
  set math.equation(numbering:"(1)",number-align:right)
  let targets(c)={if c.func()==ref{(c.target,)}else{let kids=c.at("children",default:());let b=c.at("body",default:none);let child=c.at("child",default:none);let cap=c.at("caption",default:none);kids.map(targets).flatten()+(if b==none{()}else{if b.func()==text{()}else{targets(b)}})+(if child==none{()}else{targets(child)})+(if cap==none{()}else{targets(cap)})}}
  let used=slots.keys().filter(k=>k!="bib_entries").map(s).filter(has).map(targets).flatten()
  show math.equation.where(block:true):e=>{
    if e.numbering==none{return e}
    let id=e.at("label",default:none)
    if id==none or id not in used{
      counter(math.equation).update(n=>calc.max(0,n - 1))
      math.equation(e.body,block:true,numbering:none,alt:e.alt)
    }else{e}
  }
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let title()=block(width:100%,above:0pt,below:12pt,align(center,text(size:14.4pt,weight:"bold",meta.title)))
  if mode=="response"{
    set page(header:none,footer:none)
    title()
    if named{sec([Response to reviewers],"response-letter")}
    return
  }
  align(center,text(font:latin-sans,size:12pt,weight:"bold")[A manuscript submitted to Carpathian Mathematical Publications])
  grid(columns:(1fr,auto),text(size:8pt)[ISSN 2075-9827 and e-ISSN 2313-0210],text(size:8pt)[https://journals.pnu.edu.ua/index.php/cmp])
  v(21.6pt)
  title()
  if named and authors.len()>0{block(width:100%,above:5pt,below:8pt,align(center,strong(authors.map(a=>a.name).join(", "))))}
  if has(g("msc")){footnote(numbering:n=>[],[2020 #emph[Mathematics Subject Classification:] #g("msc").]);counter(footnote).update(0)}
  if named and has(s("funding")){footnote(numbering:n=>[],s("funding"));counter(footnote).update(0)}
  if named and has(s("author-note")){footnote(s("author-note"))}
  block(width:100%,inset:(x:18pt),above:6pt,below:10pt,{
    set text(size:10pt)
    set par(leading:3.2pt,spacing:3.2pt,first-line-indent:0pt,justify:true)
    if has(s("abstract")){s("abstract");parbreak()}
    if meta.keywords_list.len()>0{[#emph[Key words and phrases:] #meta.keywords_list.join(", ").];parbreak()}
    if named and authors.len()>0{
      pdf.artifact(line(length:15%,stroke:.5pt))
      v(.2in)
      for a in authors{
        let data=units(a)+(a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(has)
        if data.len()>0{[#data.dedup().join("; ") (#a.name)];parbreak()}
      }
      let emails=authors.filter(a=>has(a.at("email",default:"")))
      if emails.len()>0{[#emph[e-mail:] #emails.map(a=>[#a.email (#a.name)]).join(", ")];parbreak()}
    }
  })
  v(22pt)
  oni-run-in-headings(s("body"),levels:range(4,11))
  if named{sec([Acknowledgements],"acknowledgements")}
  if has(s("supplementary")){sec([Supplementary material],"supplementary")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3.2pt,entry-spacing:3.2pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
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
        group.join()
      }
    }
  }
  if has(s("abstract-translated")) or has(g("title_uk")) or has(g("keywords_uk")){
    align(center,pdf.artifact(line(length:25%,stroke:1pt)))
    block(width:100%,inset:(x:18pt),above:10pt,below:10pt,{
      set text(size:10pt,lang:"uk")
      set par(leading:3.2pt,spacing:3.2pt,first-line-indent:0pt)
      if named and has(g("authors_uk")){g("authors_uk");[. ]}
      if has(g("title_uk")){emph(g("title_uk"));parbreak()}
      if has(s("abstract-translated")){s("abstract-translated");parbreak()}
      if has(g("keywords_uk")){[#emph[Ключові слова і фрази:] #g("keywords_uk")]}
    })
  }
  if named and has(s("response-letter")){
    if mode=="complete"{pagebreak(weak:true);sec([Response to reviewers],"response-letter")}else{block([Response to reviewers is supplied separately.])}
  }
}
