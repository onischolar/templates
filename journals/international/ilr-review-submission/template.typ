#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], [ ], ())
  let present(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "manuscript")
  let people = if named {meta.authors} else {()}
  set document(title: meta.title, author: people.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: ("Times New Roman",)+latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: 15.6pt, spacing: 15.6pt, justify: false)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width:100%, above:23.6pt, below:15.6pt, sticky:true)
  show heading: set text(size:12pt, weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:2): set text(style:"normal")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt, leading:4pt, spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show: oni-figures
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      for v in (a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Correspondence","contact-details")
    section("Current professional titles","professional-titles")
    section("Acknowledgements","acknowledgements")
    section("Data and program availability","data-availability")
  }
  let art-counter(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-num(f)=numbering(f.numbering,art-counter(f))
  let art-id(k,n)=label("journal-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  let image-alts(c)={
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let xs=c.at("children",default:())
    if c.has("body"){xs.push(c.body)}
    xs.map(image-alts).flatten()
  }
  let record(f)=context{
    let parts=oni-parts(f)
    if parts==none{return f}
    let alt=parts.body
    let desc=image-alts(alt).dedup().join("; ")
    let accessible=if has(f.at("alt",default:none)){f.alt}else if has(desc){desc}else{(if f.kind==table{"Table "}else{"Figure "})+str(art-num(f))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,raw:false,n:art-num(f),supplement:f.supplement,body:parts.body,title:parts.title,translated:parts.translated,note:parts.note,footnotes:parts.footnotes,alt:accessible))<journal-art>])
    if mode=="manuscript" {
      if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[\[Table #art-num(f) near here\]\]]))}
      else{block(width:100%,above:6pt,below:6pt,align(center,[\[\[Figure #art-num(f) near here\]\]]))}
    }
  }
  let record-table(t)={
    pdf.artifact([
      #metadata((kind:table,raw:true,body:t))<journal-art>
      #if mode=="manuscript" {block(width:100%,above:6pt,below:6pt,align(center,[\[\[Table near here\]\]]))}
    ])
  }
  show ref:r=>context{
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<journal-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let lab=if r.supplement==auto{f.supplement}else{r.supplement}
      link(art-id(f.kind,art-num(f)),[#if lab!=none{[#lab ]}#art-num(f)])
    }else{r}
  }
  let deferred(k,artwork:false)=context{
    let rows=query(<journal-art>).map(m=>m.value).filter(r=>r.kind==k)
    if k==image and not artwork and (rows.len()>0 or present("figure-legends")){
      if query(<journal-art>).any(m=>m.value.kind==table){pagebreak(weak:true)}
      heading(numbering:none)[Figure legends]
    }
    for r in rows{
      if k==table or artwork{pagebreak(weak:true)}
      if r.raw {r.body;continue}
      pdf.artifact([#metadata(none)#art-id(k,r.n)])
      if k==table or artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:r.alt)
          oni-figure(r.body,kind:r.kind,caption:r.title)
        }
      }else{
        block(width:100%,above:6pt,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="title"{title();identity()}
  else if mode=="abstract"{
    title()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
  }
  else if mode=="supplement"{
    title()
    section("Online Appendix","supplement")
    refs()
  }
  else{
    if mode=="review-copy"{
      title()
      if named{identity()}
      section("Abstract","abstract")
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
      if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
    }else if has(meta.title) or present("abstract") or meta.keywords_list.len()>0 or has(g("jel_codes")){
      if named{title();identity()}
      notice(if meta.lang_code=="zh"{[摘要、关键词和JEL分类号请在投稿网站单独填写，可切换“在线摘要”查看。]}else{[Enter the title, abstract, keywords and JEL codes separately on the submission website. Select Online abstract to view the details.]})
    }
    {
      show heading.where(level:1): h=>if lower(str(h.body.at("text",default:"")))=="introduction"{metadata(none)}else{h}
      if mode=="manuscript"{
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        show table:record-table
        s("body")
        s("figures")
        s("tables")
      }else{
        s("body")
        section("Figures","figures")
        section("Tables","tables")
      }
    }
    refs()
    if mode=="manuscript"{
      deferred(table,artwork:true)
      deferred(image,artwork:true)
    }
    appendix()
    if mode=="review-copy"{section("Online Appendix","supplement")}
    else if present("supplement"){notice([Online appendix material is submitted separately. Select Separate supplementary material to view or export it.])}
  }
}
