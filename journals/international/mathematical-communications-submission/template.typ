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
  let affs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:30mm,y:35mm),header:context{
    let n=counter(page).get().first()
    if n==1{pdf.artifact(align(right,text(size:12pt,weight:"bold")[Mathematical Communications]))}
    else{
      let r=if calc.rem(n,2)==1{if has(g("short_title")){g("short_title")}else{meta.title}}else{if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}}
      pdf.artifact(align(center,text(size:8pt,smallcaps(r))))
    }
  },footer:context{pdf.artifact(align(center,text(size:10pt,str(counter(page).get().first()))))})
  set text(font:("TeX Gyre Termes",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:15pt,leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:10pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:12pt)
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
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let title()=block(width:100%,above:0pt,below:12pt,align(center,text(size:14.4pt,weight:"bold",meta.title)))
  if mode=="response"{
    set page(header:none,footer:none)
    title()
    if named{sec([Response to reviewers],"response-letter")}
    return
  }
  title()
  if named and authors.len()>0{
    block(width:100%,above:5pt,below:8pt,align(center,text(size:12pt,{
      for (i,a) in authors.enumerate(){
        if i>0{if i==authors.len()-1{[, and ]}else{[, ]}}
        a.name
        let idx=units(a).map(u=>affs.position(v=>v==u)+1)
        if idx.len()>0{super(idx.map(str).join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
    })))
    block(width:100%,above:4pt,below:8pt,text(size:9pt,{
      for (i,u) in affs.enumerate(){super(str(i+1));h(.3em);u;linebreak()}
      for a in authors{
        let vals=(a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(v=>has(v) and v not in affs)
        if vals.len()>0{[#a.name: #vals.join("; ")];linebreak()}
      }
    }))
    let emails=authors.filter(a=>has(a.at("email",default:"")))
    if emails.len()>0{footnote(numbering:n=>[],[Email addresses: #emails.map(a=>[#a.email (#a.name)]).join("; ")]);counter(footnote).update(0)}
    let correspondents=authors.filter(a=>a.at("corresponding",default:false))
    if correspondents.len()>0{footnote(numbering:n=>[],[#super("*")Corresponding author#if correspondents.len()>1{[s]}: #correspondents.map(a=>a.name).join(", ")]);counter(footnote).update(0)}
    if has(s("author-note")){footnote(s("author-note"))}
    if has(s("funding")){footnote(s("funding"))}
  }
  block(width:100%,above:6pt,below:6pt,pdf.artifact(line(length:100%,stroke:.5pt)))
  if has(s("abstract")){block(width:100%,above:6pt,below:6pt,{set par(first-line-indent:0pt);text(size:9pt,[#strong[Abstract.] #s("abstract")])})}
  if has(g("msc")){block(text(size:9pt,[#strong[AMS subject classifications:] #g("msc")]))}
  if meta.keywords_list.len()>0{block(text(size:9pt,[#strong[Keywords:] #meta.keywords_list.join("; ")]))}
  block(width:100%,above:6pt,below:6pt,pdf.artifact(line(length:100%,stroke:.5pt)))
  s("body")
  if named{sec([Acknowledgements],"acknowledgements")}
  if has(s("supplementary")){sec([Supplementary material],"supplementary")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:4pt)}else{s("bib_manual")}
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
  if named and has(s("response-letter")){
    if mode=="complete"{pagebreak(weak:true);sec([Response to reviewers],"response-letter")}else{block([Response to reviewers is supplied separately.])}
  }
}
