#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    let symbols=(if a.at("corresponding",default:false) {"*"}else{""})+(if a.at("equal_contribution",default:false) {"#"}else{""})
    [#if en {a.name_en}else{a.name}#if (units.len()>1 and ids.len()>0) or symbols!="" {
      super([#if units.len()>1 and ids.len()>0 {ids.join(",")}#symbols])
    }]
  }).join([, ])
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {linebreak()}else{[; ]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,bold:false,above:0pt,below:10.5pt*.5)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,leading:10.5pt*.5,spacing:10.5pt*.5,justify:pos==left)
    align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:center+bottom,footer-descent:10pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10.5pt*.5,spacing:10.5pt*.5,justify:true)
  let author-info()={
    if authors.len()>0 {row(names(),pos:center)}
    if units.len()>0 {row(addresses(),pos:center)}
    if has(g("correspondence")) {row([通讯作者: #g("correspondence")])}
    else {
      let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if corr.len()>0 {row([通讯作者: #corr.map(a=>[#a.name, E-mail: #a.email]).join([; ])])}
    }
    let equal=authors.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>0 {row([共同第一作者: #equal.map(a=>a.name).join([, ])])}
    let orcids=authors.filter(a=>has(a.at("orcid",default:"")))
    for a in orcids {
      let v=a.orcid
      let u=if v.starts-with("https://orcid.org/") {v}else{"https://orcid.org/"+v}
      row([#a.name, ORCID: #link(u,u)],size:9pt)
    }
    if has(g("funding")) {row([基金项目: #g("funding")])}
    if has(g("title_en")) {row(g("title_en"),font:latin-serif,pos:center,bold:true)}
    if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,pos:center)}
    if units.any(u=>enunit(u)!=none) {row(addresses(en:true),font:latin-serif,pos:center)}
    if has(g("correspondence_en")) {row([Author for correspondence: #g("correspondence_en")],font:latin-serif)}
    else {
      let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("name_en",default:"")) and has(a.at("email",default:"")))
      if corr.len()>0 {
        row([#if corr.len()>1 {[Co-authors for correspondence: ]}else{[Author for correspondence: ]}
          #corr.map(a=>[#a.name_en, E-mail: #a.email]).join([; ])],font:latin-serif)
      }
    }
    if equal.any(a=>has(a.at("name_en",default:""))) {
      row([Co-first authors: #equal.filter(a=>has(a.at("name_en",default:""))).map(a=>a.name_en).join([, ])],font:latin-serif)
    }
    if has(g("funding_en")) {row([Supported by #g("funding_en")],font:latin-serif)}
  }
  if named and g("mode")=="info" {
    if has(g("cover_letter")) {
      row([投稿信],pos:center,bold:true,below:10pt)
      row(g("cover_letter"))
      pagebreak(weak:true)
    }
    row([文稿简要信息],pos:center,bold:true,below:10pt)
    row(meta.title,pos:center,bold:true)
    author-info()
    if has(g("author_contribution")) {row([作者分工: #g("author_contribution")])}
    if has(s("acknowledgements")) {row([致谢: #s("acknowledgements")])}
  }else{
    set par.line(numbering:n=>if calc.rem(n,2)==0 {text(size:8pt,str(n))}else{none},number-clearance:10pt)
    show raw:set par.line(numbering:none)
    show figure:set par.line(numbering:none)
    show footnote.entry:set par.line(numbering:none)
    row(meta.title,pos:center,bold:true,below:10.5pt)
    if named {author-info()}
    if has(s("abstract")) {row([#strong[摘要:] #s("abstract")])}
    if meta.keywords_list.len()>0 {row([#strong[关键词:] #meta.keywords_list.join("; ")])}
    if not named and has(g("title_en")) {row(g("title_en"),font:latin-serif,pos:center,bold:true,above:6pt)}
    if has(s("abstract-en")) {
      row([ABSTRACT],font:latin-serif,bold:true,above:6pt)
      row(s("abstract-en"),font:latin-serif)
    }
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
    set heading(numbering:"1.1")
    show heading:it=>block(width:100%,sticky:true,above:7pt,below:10.5pt*.5,{
      set par(first-line-indent:0pt,leading:10.5pt*.5,spacing:10.5pt*.5)
      let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(2em)]}else{[]}
      text([#mark#it.body],font:zh-serif,size:10.5pt,weight:"bold")
    })
    show figure:set block(above:7pt,below:7pt)
    set figure(gap:5pt)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(2em))
    show figure.where(kind:table):set text(size:8pt/.85)
    show figure.caption:set text(font:zh-serif,size:8pt/.85)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show figure.caption.where(position:top):set block(sticky:true)
    set table(align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:10.5pt,font:zh-serif)
    show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set math.equation(numbering:"(1)",supplement:[式])
    show footnote.entry:set text(size:9pt,font:zh-serif)
    show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    set footnote.entry(indent:0pt,gap:4pt,clearance:10.5pt*1.5)
    let body=s("body")
    let parts=body.fields().at("children",default:(body,))
    let candidate(c)=(c.func()==figure and c.kind in (image,table)) or (repr(c.func())=="styled" and repr(c.child.func())=="context")
    let observe(i,c)={
      show figure:f=>{
        if f.kind in (image,table) {[#metadata((index:i,kind:if f.kind==table {"table"}else{"image"}))<oni-exhibit-kind>]}
        f
      }
      c
    }
    let kind-at(i)={
      let mark=query(<oni-exhibit-kind>).find(x=>x.value.index==i)
      if mark==none {none}else{mark.value.kind}
    }
    context {
      show heading.where(level:1):h=>context {
        let first=query(heading.where(level:1)).first(default:none)
        if h.body==[引言] and first!=none and h.location()==first.location() {counter(heading).update(0)}else{h}
      }
      for (i,c) in parts.enumerate() {
        if not candidate(c) {c}
        else if kind-at(i)==none {observe(i,c)}
      }
    }
    if has(g("data_statement")) {row([#strong[数据可用性声明:] #g("data_statement")],above:5pt)}
    if has(g("ai_statement")) {row([#strong[AI使用声明:] #g("ai_statement")],above:5pt)}
    if named and has(g("author_contribution")) {row([#strong[作者分工:] #g("author_contribution")],above:5pt)}
    if named and has(s("acknowledgements")) {row([#strong[致谢:] #s("acknowledgements")],above:5pt)}
    if has(s("bibliography")) {
      heading(numbering:none)[参考文献]
      let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      if overrides.len()>0 and slots.bib_entries.len()>0 {
        let entries=slots.bib_entries.map(e=>{
          let o=overrides.find(x=>x.first()==e.key)
          if o!=none {e.insert("body",text(o.last()))}
          e
        })
        set text(size:10.5pt)
        render-bib(s("bib_manual"),size:10.5pt,leading:10.5pt*.5)
        oni-bib-default(entries:entries,leading:10.5pt*.5)
      }else{render-bib(s("bibliography"),size:10.5pt,leading:10.5pt*.5)}
    }
    context {
      let exhibits=parts.enumerate().filter(((i,c))=>kind-at(i)!=none)
      if exhibits.len()>0 or has(s("tables")) or has(s("figures")) {
        pagebreak(weak:true)
        for (i,c) in exhibits.filter(((i,c))=>kind-at(i)=="table") {observe(i,c);place.flush()}
        if has(s("tables")) {s("tables");place.flush()}
        for (i,c) in exhibits.filter(((i,c))=>kind-at(i)=="image") {observe(i,c);place.flush()}
        if has(s("figures")) {s("figures");place.flush()}
      }
    }
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + str(ns.first()) + " " }
      else { numbering("1.1",..ns) + " " }
    },supplement:[节])
    show heading.where(level:1):hd=>context {
      block(width:100%,sticky:true,above:7pt,below:5.25pt,text(font:zh-serif,size:10.5pt,weight:"bold",
        [附录 #counter(heading).at(hd.location()).first() #h(1em) Appendix #counter(heading).at(hd.location()).first() #h(1em) #hd.body]))
    }
    let part(run)=if run.len()>0{context{
      let idx=calc.max(1,counter(heading).get().first())
      let num(n)="附"+str(idx)+"-"+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    if has(s("appendix")) {pagebreak(weak:true);render-appendix(s("appendix"), bare:{heading(numbering:none)[附录 1 Appendix 1]})}
  }
}
