#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(t,v)=if has(v){heading(numbering:none,t);v}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let running=if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:15mm,right:15mm,top:28.5mm,bottom:28.5mm),header-ascent:18pt,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if running.clusters().len()>80{running.clusters().slice(0,80).join("")+"…"}else{running}
      pdf.artifact(grid(columns:(1fr,auto),align:(left,right),text(size:11pt,if has(r){r}else{[Journal of Mathematics and Computer Science]}),text(size:11pt,str(n))))
    }
  })
  set text(font:("Palatino","TeX Gyre Pagella","P052")+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.6pt,spacing:2.6pt,first-line-indent:17pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:11pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(left)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show figure.where(kind:"algorithm"):set block(above:7pt,below:7pt)
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  align(center,text(size:13pt,weight:"bold")[Journal of Mathematics and Computer Science])
  align(center,text(size:8pt)[ISSN 2008-949X])
  v(13pt)
  block(above:0pt,below:15pt,align(left,text(size:14.4pt,weight:"bold",meta.title)))
  if named and authors.len()>0{
    block(above:0pt,below:8pt,text(font:latin-sans,size:10.4pt,authors.map(a=>{
      let nums=units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1))
      let marks=nums+(if a.at("corresponding",default:false){("*",)}else{()})
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", ")))
    for i in range(affiliations.len()){
      block(above:0pt,below:4pt,text(font:latin-sans,size:8.5pt,style:"italic",[#super(numbering("a",i+1))#affiliations.at(i)]))
    }
    let contacts=authors.map(a=>{
      let v=(a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(has)
      if v.len()>0{[#a.name: #v.join("; ")]}else{[]}
    }).filter(has)
    if contacts.len()>0 or authors.any(a=>a.at("corresponding",default:false)){
      footnote(numbering:n=>[],[
        #let corr=authors.filter(a=>a.at("corresponding",default:false))
        #if corr.len()>0{[*Corresponding author:* #corr.map(a=>a.name).join(", "). #linebreak()]}
        #contacts.join(linebreak())
      ])
      counter(footnote).update(0)
    }
    if has(s("author-note")){footnote(s("author-note"))}
  }
  {
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    if has(s("abstract")){block(above:7pt,below:9pt,{strong[Abstract];parbreak();text(size:9pt,s("abstract"))})}
    if meta.keywords_list.len()>0{block(above:5pt,text(size:9pt,[*Keywords:* #meta.keywords_list.join(", ")]))}
    if has(g("msc")){block(above:5pt,text(size:9pt,[*2020 MSC:* #g("msc")]))}
    v(8pt)
    pdf.artifact(line(length:100%,stroke:0.5pt))
    v(6pt)
  }
  {
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:5pt) if g("line_numbers",d:true)
    show selector(raw).or(figure).or(table).or(footnote.entry):set par.line(numbering:none)
    let sections(doc,app:false)={
      let nodes=doc.at("children",default:(doc,))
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
        let prefix=if app{numbering("A",calc.max(1,number))}else{str(calc.max(1,number))}
        counter(math.equation).update(0)
        let kinds=("theorem","lemma","proposition","corollary","definition","example","remark","algorithm")
        for kind in kinds{counter(figure.where(kind:kind)).update(0)}
        {
          let num(n)=[#prefix.#n]
          set math.equation(numbering:n=>[(#num(n))])
          show figure.where(kind:"theorem"):set figure(numbering:num)
          show figure.where(kind:"lemma"):set figure(numbering:num)
          show figure.where(kind:"definition"):set figure(numbering:num)
          show figure.where(kind:"proposition"):set figure(numbering:num)
          show figure.where(kind:"corollary"):set figure(numbering:num)
          show figure.where(kind:"example"):set figure(numbering:num)
          show figure.where(kind:"remark"):set figure(numbering:num)
          show figure.where(kind:"algorithm"):set figure(numbering:num)
          if app{
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
          }
          show figure.where(kind:image):set figure(numbering:num) if app
          show figure.where(kind:table):set figure(numbering:num) if app
          let env-count=0
          for node in group{
            if node.func()==figure and node.kind in kinds{
              env-count+=1
              let label-number=env-count
              show figure.where(kind:node.kind):set figure(numbering:n=>num(label-number))
              node
            }else{node}
          }
        }
      }
    }
    sections(s("body"))
    s("tables");s("figures")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1.",supplement:[Appendix])
      show heading.where(level:1):h=>context{block(above:11pt,below:8pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
      sections(s("appendix"),app:true)
    }
    if named{
      head([Acknowledgment],s("acknowledgements"))
      head([Funding],s("funding"))
      head([Author contributions],s("author-contributions"))
    }
    head([Data availability],safe("data-availability"))
    head([Conflict of interest],safe("competing-interests"))
    head([Supplementary material],s("supplementary"))
    head([Declaration of AI Use],safe("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")){
      set par.line(numbering:none)
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }
  }
}
