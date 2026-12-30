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
  let running=if named{if has(g("short_authors")){g("short_authors")}else{authors.map(a=>a.name).join(" · ")}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:21mm,y:29.7mm),header-ascent:20pt,footer-descent:24pt,header:context{
    let n=counter(page).get().first()
    if n>1{
      let r=if running.clusters().len()>95{running.clusters().slice(0,95).join("")+"…"}else{running}
      pdf.artifact(grid(columns:(1fr,8fr,1fr),align:(left,center,right),[],text(size:9pt,r),text(size:9pt,str(n))))
    }
  },footer:context{
    if counter(page).get().first()>1{pdf.artifact(block(width:100%,{
      line(length:100%,stroke:1pt)
      grid(columns:(1fr,auto),align:(left,right),text(size:9pt)[Dolomites Research Notes on Approximation],text(size:9pt)[ISSN 2035-6803])
    }))}
  })
  set text(font:("Charter","XCharter","Bitstream Charter")+latin-serif,size:9pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:13.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set block(above:11pt,below:7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(weight:"bold",size:9pt)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:2):set text(size:10pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show figure.where(kind:"algorithm"):set block(above:7pt,below:7pt)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt,weight:"bold")
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set table(inset:3pt)
  show table:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:7pt)
  show footnote.entry:set par(leading:1pt,spacing:1pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}else{r}
  }
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  align(center,text(size:13pt)[Dolomites Research Notes on Approximation])
  pdf.artifact(line(length:100%,stroke:0.6pt))
  v(27pt)
  block(above:0pt,below:15pt,align(center,text(size:17pt,meta.title)))
  if named and authors.len()>0{
    align(center,text(size:10pt,authors.map(a=>{
      let nums=units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1))
      [#a.name#if nums.len()>0{super(nums.join(","))}]
    }).join(" · ")))
    if affiliations.len()>0 or authors.any(a=>has(a.at("email",default:"")) or has(a.at("address",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:"")) or has(a.at("orcid",default:""))){
      footnote(numbering:n=>[],[
        #for i in range(affiliations.len()){
          [#super(numbering("a",i+1))#affiliations.at(i)]
          linebreak()
        }
        #for a in authors{
          let info=(a.at("email",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:""),a.at("orcid",default:"")).filter(has)
          if info.len()>0{[#a.name: #info.join("; ")];linebreak()}
        }
      ])
      counter(footnote).update(0)
    }
    if has(s("author-note")){footnote(s("author-note"))}
  }
  if has(s("abstract")) or meta.keywords_list.len()>0 or has(g("msc")){
    align(center,block(width:80%,above:20pt,below:27pt,{
      pdf.artifact(line(length:100%,stroke:0.5pt))
      v(8pt)
      align(center,block(width:90%,{
        set text(size:8pt)
        set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:true)
        if has(s("abstract")){align(center,strong[Abstract]);s("abstract");parbreak()}
        if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
        if has(g("msc")){[*MSC 2020:* #g("msc")]}
      }))
      v(8pt)
      pdf.artifact(line(length:100%,stroke:0.5pt))
    }))
  }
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
      let kinds=("theorem","lemma","proposition","corollary")
      for kind in kinds+("definition","example"){counter(figure.where(kind:kind)).update(0)}
      if app{
        counter(math.equation).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
      {
        let num(n)=[#prefix.#n]
        set math.equation(numbering:n=>[(#num(n))]) if app
        show figure.where(kind:image):set figure(numbering:num) if app
        show figure.where(kind:table):set figure(numbering:num) if app
        show figure.where(kind:"definition"):set figure(numbering:num)
        show figure.where(kind:"example"):set figure(numbering:num)
        let shared-count=0
        for node in group{
          if node.func()==figure and node.kind in kinds{
            shared-count+=1
            let label-number=shared-count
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
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(above:11pt,below:7pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    sections(s("appendix"),app:true)
  }
  if named{
    head([Acknowledgements],s("acknowledgements"))
    if has(s("funding")){block([*Funding:* #s("funding")])}
    head([Author contributions],s("author-contributions"))
  }
  head([Data availability],safe("data-availability"))
  head([Conflict of interest],safe("competing-interests"))
  head([Declaration of AI Use],safe("ai-declaration"))
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:3pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
  head([Supplementary material],s("supplementary"))
}
