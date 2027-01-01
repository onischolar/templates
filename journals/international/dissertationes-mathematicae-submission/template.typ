#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let key(k)=if named{k}else{k+"-blind"}
  let mode=m("document_part",d:"main")
  let short=if has(m("running_title")){m("running_title")}else{meta.title}
  let names=if named{if has(m("running_authors")){m("running_authors")}else{people.map(a=>a.name).join(", ")}}else{[]}
  let mark(t)=pdf.artifact([#metadata(t)<dis-front>])
  let pg()=here().page()
  let front-kind(p)=query(<dis-front>).filter(x=>x.location().page()==p).map(x=>x.value).first(default:"body")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:168mm,height:238mm,margin:(inside:51.3pt,outside:41.7pt,top:61.8pt,bottom:50.5pt),header:context{
    let p=pg()
    if front-kind(p)=="body"{
      set text(size:8.97pt)
      grid(columns:(1fr,1fr),align:(left,right),if calc.odd(p){short}else{str(p)},if calc.odd(p){str(p)}else{names})
    }
  },footer:context{
    if front-kind(pg())=="plain"{align(center,text(size:6.97pt,"["+str(pg())+"]"))}
  })
  set text(font:latin-serif.slice(4),size:9.96pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:15pt,leading:2.99pt,spacing:2.99pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:9.96pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):h=>context{block(width:100%,above:24pt,below:12pt,sticky:true,align(center,text(size:11.96pt,weight:"bold",[#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#h.body])))}
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8.97pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8.97pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(inset:4pt,align:left+top,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(label,k)=if present(k){block(width:100%,above:12pt,below:6pt,[#emph(label) #s(k)]);parbreak()}
  let cover-title()={
    mark("cover")
    v(1fr)
    if named and people.len()>0{block(width:100%,below:14pt,align(center,text(size:9.96pt,weight:"bold",people.map(a=>a.name).join(", ",last:" and "))))}
    block(width:100%,align(center,text(size:11.96pt,weight:"bold",meta.title)))
    v(1fr)
  }
  let contact()=if named and (people.len()>0 or present("author-details") or present("appendix-authors") or present("source-note")){
    mark("cover")
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      set par(first-line-indent:0pt)
      block(width:100%,above:8pt,below:8pt,{
        a.name
        if a in marked or (marked.len()==0 and a==fallback){[ (corresponding author)]}
        parbreak()
        let parts=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has)
        for u in parts{u;parbreak()}
        for k in ("department","address","city","country","location","email","orcid","present_address"){if has(a.at(k,default:"")){if k=="present_address"{[Present address: ]};a.at(k);parbreak()}}
      })
    }
    section("Author details.","author-details")
    section("Appendix authors.","appendix-authors")
    section("Title note.","source-note")
  }
  let toc()={
    mark("plain");v(76pt)
    heading(numbering:none,outlined:false)[Contents]
    {set text(size:8.97pt,top-edge:1em,bottom-edge:0pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt);outline(title:none,depth:3)}
  }
  let abstract()={
    mark("plain");v(76pt);heading(numbering:none,outlined:false)[Abstract]
    set text(size:8.97pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    for k in ("abstract","abstract-translated"){if present(k){s(k);parbreak()}}
    if named{section("Acknowledgements.","acknowledgements")}
    section("Funding.",key("funding"))
    section("Author contributions.",key("author-contributions"))
    if has(m("msc_primary")) or has(m("msc_secondary")){block([_2020 Mathematics Subject Classification:_ #m("msc_primary")#if has(m("msc_secondary")){[; #m("msc_secondary")] }])}
    if meta.keywords_list.len()>0{block([_Key words and phrases:_ #meta.keywords_list.join(", ")])}
  }
  let shared=counter("dis-theorems")
  let kinds=("theorem","proposition","lemma","corollary","definition","example","remark","algorithm")
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:"theorem").or(..kinds.slice(1).map(k=>figure.where(kind:k))):set figure(numbering:n=>num(calc.max(1,shared.get().first())))
    oni-run-in-headings({for x in run{if x.func()==figure and x.kind in kinds{shared.step()};x}},levels:(4,5))
  }
  let body(content,appendix:false)=context{
    let items=content.at("children",default:(content,))
    let ch=counter(heading).get().first()
    let run=()
    for x in items{
      if x.func()==heading and x.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        ch+=1;run=();shared.update(0);counter(math.equation).update(0)
      }
      run.push(x)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:8.97pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    if named{for a in people{block(a.name)}}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    if present("supplementary"){body(s("supplementary"))}
    section("Supplementary captions.", "supplementary-caption")
  }
  let cover=s(key("cover-letter"))
  if mode=="cover-letter"{block(strong(meta.title));if named{block(people.map(a=>a.name).join(", "))};cover;return}
  if mode=="supplement"{block(strong(meta.title));supplement();refs();return}
  cover-title();pagebreak(weak:true)
  if named and (people.len()>0 or present("author-details") or present("appendix-authors") or present("source-note")){contact();pagebreak(weak:true)}
  if mode=="title"{return}
  toc();pagebreak(weak:true)
  abstract();pagebreak(weak:true)
  mark("plain");v(76pt)
  if present("body"){body(s("body"))}
  if not named{section("Title note.","source-note-blind")}
  section("AI disclosure.",key("ai-declaration"))
  if present("figures"){s("figures")}
  if present("tables"){s("tables")}
  if present("appendix"){{
    shared.update(0);counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,above:24pt,below:12pt,sticky:true,align(center,text(size:11.96pt,weight:"bold",[Appendix #counter(heading).display("A"). #h.body])))}
    body(s("appendix"),appendix:true)
  }}
  section("Additional notes.","notes")
  section("Figure legends.","figure-legends")
  section("Table legends.","table-legends")
  refs()
  if present("supplementary") and mode=="main"{block([Supplementary material is supplied separately.]);section("Supplementary captions.","supplementary-caption")}
  if has(cover) and mode=="main"{block([The cover letter is supplied separately.])}
  if mode=="complete"{
    if present("supplementary"){pagebreak(weak:true);supplement()}
    if not present("supplementary"){section("Supplementary captions.","supplementary-caption")}
    if has(cover){pagebreak(weak:true);heading(numbering:none)[Cover letter];cover}
  }else if not present("supplementary"){section("Supplementary captions.","supplementary-caption")}
}
