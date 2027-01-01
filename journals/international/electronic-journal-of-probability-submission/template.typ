#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let journal="Electronic Journal of Probability"
  let size=8.97pt
  let baseline=12.55pt
  let small=8.07pt
  let headsize=8.97pt
  let title-size=12.9pt
  let short=if has(g("running_title")){g("running_title")}else{meta.title}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{authors.map(a=>a.name).join(", ")}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3.5cm,header-ascent:33%,footer-descent:55%,header:context{
    if here().page()>1{align(center,text(size:headsize,short))}
  },footer:context{
    if here().page()>1{align(center,text(size:8.07pt,[Page #counter(page).display()/#counter(page).final().first()]))}
  })
  set text(font:latin-serif,size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:baseline,below:baseline*.5,sticky:true)
  show heading.where(level:1):set text(size:10.76pt)
  show heading.where(level:2):set block(above:baseline*1.5,below:baseline/2)
  
  show heading.where(level:3):set block(above:baseline/2,below:0pt)
  show heading.where(level:4):set block(above:baseline/2,below:0pt)
  set enum(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:small)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:headsize)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let section(label,v)=if has(v){block(width:100%,above:baseline,below:baseline/2,[#strong(label) #v]);parbreak()}
  let msc()={
    if has(g("msc_primary")) or has(g("msc_secondary")){[ #strong[MSC2020 subject classifications:] #if has(g("msc_secondary")){[Primary #g("msc_primary"), Secondary #g("msc_secondary")]}else{g("msc_primary")}.];parbreak()}
  }
  let keys()=if meta.keywords_list.len()>0{[#strong[Keywords:] #meta.keywords_list.join("; ").];parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:small,leading:2.5pt,entry-spacing:2.5pt)}else{s("bib_manual")}
  }
  let elems(x)=x.fields().at("children",default:(x,))
  let shared=counter("lem-shared")
  let kinds=("theorem","lemma","proposition","corollary","definition","example","remark","algorithm")
  let section-content(run,ch,appendix)={
    let num(n)=if ch==0{str(n)}else{numbering(if appendix{"A.1"}else{"1.1"},ch,n)}
    set math.equation(numbering:n=>[(#num(n))])
    show figure.where(kind:"theorem").or(..kinds.slice(1).map(k=>figure.where(kind:k))):set figure(numbering:n=>num(calc.max(1,shared.get().first())))
    set figure(numbering:num) if appendix
    oni-run-in-headings({for item in run{if item.func()==figure and item.kind in kinds{shared.step()};item}},levels:range(3,11))
  }
  let body(content,appendix:false)=context{
    let ch=counter(heading).get().first()
    let run=()
    for item in elems(content){
      if item.func()==heading and item.at("depth",default:1)==1{
        if run.len()>0{section-content(run,ch,appendix)}
        run=()
        ch+=1
        shared.update(0)
        counter(math.equation).update(0)
        for kind in ("theorem","lemma","proposition","corollary","definition","algorithm"){counter(figure.where(kind:kind)).update(0)}
        if appendix{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      }
      run.push(item)
    }
    if run.len()>0{section-content(run,ch,appendix)}
  }
  let cover=s(if named{"cover-letter"}else{"cover-letter-blind"})
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplementary");section([Supplementary captions.],s("supplementary-caption"))}
  if mode=="cover-letter"{
    set page(paper:"a4",margin:25mm,header:none)
    set text(size:12pt)
    block(width:100%,below:10pt,strong[Cover letter])
    block(width:100%,below:8pt,strong(meta.title))
    if named{authors.map(a=>a.name).join(", ");parbreak()}
    cover
  }else if mode=="supplement"{block(strong(meta.title));if named{authors.map(a=>a.name).join(", ");parbreak()};supplement();bib()}
  else{
    v(45pt)
    align(center,{
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:14pt,sticky:true,text(size:title-size,weight:"bold",[#meta.title#let f=s(if named{"funding"}else{"funding-blind"});#if has(f){footnote(numbering:"*",f)}]))
      if named{
        let marked=authors.filter(x=>x.at("corresponding",default:false))
        let fallback=authors.find(x=>has(x.at("email",default:"")))
        let author-line=authors.map(a=>{
          let orgs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
          let contact=orgs+("department","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
          [#a.name#if contact.len()>0{footnote(numbering:"*",[#contact.join("; ")#if a in marked or (marked.len()==0 and a==fallback){[ (corresponding author)]}])}]
        }).join(", ",last:" and ")
        if has(author-line){block(width:100%,below:8pt,text(size:10.76pt,author-line))}
        if has(g("dedicatory")){block(text(style:"italic",g("dedicatory")))}
        if present("source-note"){block(s("source-note"))}
      }else if present("source-note-blind"){block(s("source-note-blind"))}
    })
    {
      set par(first-line-indent:0pt)
      block(width:100%,align(center,strong[Abstract]))
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("abstract-translated")){s("abstract-translated");parbreak()}
      block(width:100%,above:6pt,text(size:small,{
        keys();msc()
        if named and has(g("arxiv_id")){[Supersedes #link("https://arxiv.org/abs/"+g("arxiv_id"))[arXiv:#g("arxiv_id")].];parbreak()}
        if named and has(g("hal_id")){[Supersedes #link("https://hal.science/"+g("hal_id"))[HAL:#g("hal_id")].];parbreak()}
      }))
    }
    counter(footnote).update(0)
    if has(s("body")){body(s("body"))}
    if has(s("appendix")){
      shared.update(0);counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{block(width:100%,above:baseline,below:baseline/2,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
      let ap=s("appendix")
      body(if elems(ap).any(x=>x.func()==heading and x.at("depth",default:1)==1){ap}else{heading(depth:1)[Appendix]+ap},appendix:true)
    }
    if present("figures"){s("figures")}
    if present("tables"){s("tables")}
    section([Additional notes.],s("notes"))
    section([Figure legends.],s("figure-legends"));section([Table legends.],s("table-legends"))
    section([Author contributions.],s(if named{"author-contributions"}else{"author-contributions-blind"}))
    section([AI disclosure.],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
    if mode=="main"{if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};section([Supplementary captions.],s("supplementary-caption"))}
    if has(cover) and mode=="main"{[The cover letter is supplied separately.];parbreak()}
    bib()
    if named{section([Acknowledgments.],s("acknowledgements"));section([Author details.],s("author-details"));section([Appendix authors.],s("appendix-authors"))}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}else{section([Supplementary captions.],s("supplementary-caption"))}
      if has(cover){pagebreak(weak:true);heading(numbering:none)[Cover letter];cover}
    }
  }
}
