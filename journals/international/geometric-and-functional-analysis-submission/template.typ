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
  let journal="Geometric and Functional Analysis"
  let size=10.86pt
  let baseline=13.70pt
  let small=9.96pt
  let headsize=9.96pt
  let title-size=11.96pt
  let short=if has(g("running_title")){g("running_title")}else{journal}
  let shortnames=if named{if has(g("running_authors")){g("running_authors")}else{journal}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:193mm,height:260mm,margin:(left:74.72pt,right:72.70pt,top:80pt,bottom:58.5pt),header-ascent:18pt,header:context{
    set text(size:headsize)
    if here().page()==1{grid(columns:(1fr,auto),align:(left,right),journal,counter(page).display())}else{
      grid(columns:(1fr,auto),align:(left,right),if named and calc.even(here().page()) and has(shortnames){shortnames}else{short},counter(page).display())
    }
  })
  set text(font:latin-serif.slice(4),size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:baseline - size,spacing:baseline - size,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:baseline,below:baseline*.5,sticky:true)
  show heading.where(level:1):set text(size:11.96pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(above:baseline,below:baseline/2)
  show heading.where(level:2):set text(size:size)
  show heading.where(level:3):set text(size:size,style:"italic")
  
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
  let keys()=if meta.keywords_list.len()>0{[#strong[Keywords:] #meta.keywords_list.join(", ")];parbreak()}
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8.97pt,leading:2.5pt,entry-spacing:2pt)}else{s("bib_manual")}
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
  let identity()=if named{
    let marked=authors.filter(x=>x.at("corresponding",default:false))
    let fallback=authors.find(x=>has(x.at("email",default:"")))
    for a in authors{
      let orgs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has)
      let contact=orgs+("department","address","location","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#strong(a.name)#if contact.len()>0{[ — #contact.join("; ")]}#if a in marked or (marked.len()==0 and a==fallback){[ (corresponding author)]}])
    }
    section([Author details.],s("author-details"))
  }
  let supplement()={block(strong(meta.title));block([Geometric and Functional Analysis]);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplementary");section([Supplementary captions.],s("supplementary-caption"))}
  if mode=="cover"{
    set page(paper:"a4",margin:25mm,header:none)
    set text(size:12pt)
    block(width:100%,below:10pt,strong[Cover letter])
    block(width:100%,below:8pt,strong(meta.title))
    identity();cover
  }else if mode=="supplement"{supplement();bib()}
  else{
    v(47pt)
    align(center,{
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:16pt,sticky:true,text(size:title-size,weight:"bold",upper(meta.title)))
      if named and authors.len()>0{block(width:100%,below:13pt,text(size:11.96pt,smallcaps(authors.map(a=>a.name).join(", ",last:" and "))))}
      let k=if named{"source-note"}else{"source-note-blind"}
      if present(k){block(s(k))}
    })
    {
      set par(first-line-indent:0pt)
      set text(size:small)
      if has(s("abstract")){block(width:100%,inset:(x:17pt),above:5pt,[#strong[Abstract.] #s("abstract")]);parbreak()}
      keys()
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
    if named{section([Acknowledgments.],s("acknowledgements"))}
    for (label,k) in (([Funding.],"funding"),([Competing interests.],"conflicts"),([Author contributions.],"author-contributions"),([Data availability.],"data-availability"),([AI disclosure.],"ai-declaration")){section(label,s(if named{k}else{k+"-blind"}))}
    if mode=="main"{if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()};section([Supplementary captions.],s("supplementary-caption"))}
    if has(cover) and mode=="main"{[The cover letter is supplied separately.];parbreak()}
    bib();identity()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}else{section([Supplementary captions.],s("supplementary-caption"))}
      if has(cover){pagebreak(weak:true);heading(numbering:none)[Cover letter];cover}
    }
  }
}
