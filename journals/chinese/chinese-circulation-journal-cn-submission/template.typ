#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(a=>a.name).filter(ok).dedup()
  let name(a)={
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
    let nums=ix.map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and nums.len()>0{super(nums.join(","))}]
  }
  let enname(a)=a.name_en
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22mm,top:23mm,bottom:27mm),
    numbering:"1",number-align:center+bottom,footer-descent:35%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7pt,spacing:7pt)
  let row(c,font:zh-serif,fs:10.5pt,pitch:17.5pt,where:left,weight:"regular")=block(width:100%,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let abstract(en:false)={
    let keys=("objective","methods","results","conclusions")
    let labels=if en{("Objectives","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
    let content=keys.zip(labels).map(((k,t))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if ok(c){[#strong(t) #c]}
    }).filter(x=>x!=none)
    if content.len()>0 and s(if en{"abstract-en"}else{"abstract"}) not in (none,[],[ ],"") {block(width:100%,oni-export-notice("The structured abstract is used; clear its component fields to use the unstructured abstract.","当前使用分项摘要；清空分项后可改用整段摘要。","目前使用分項摘要；清空分項後可改用整段摘要。"))}
    let a=if content.len()>0{content.join(linebreak())}else{s(if en{"abstract-en"}else{"abstract"})}
    if ok(a){row([#strong(if en{[Abstract]}else{[摘要]})　#a],font:if en{latin-serif}else{zh-serif})}
  }
  row(meta.title,font:zh-strong,fs:18pt,pitch:25pt,where:center,weight:"bold")
  if authors.len()>0{row(authors.map(name).join("　"),fs:12pt,where:center)}
  if units.len()>0{
    row(units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join(linebreak()),where:center)
  }
  abstract()
  if ok(g("registration")){row([#strong[临床试验注册：]#g("registration")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(g("title_en")){
    v(6pt)
    row(g("title_en"),font:latin-serif,fs:14pt,pitch:20pt,where:center,weight:"bold")
  }
  let ea=authors.filter(a=>ok(a.at("name_en",default:none)))
  if ea.len()>0{row(ea.map(enname).join(", "),font:latin-serif,where:center)}
  if authors.len()>0{
    let first=authors.first().affiliation_list.filter(u=>ok(u.at("name_en",default:none)))
    if first.len()>0{row(first.first().name_en,font:latin-serif,where:center)}
  }
  abstract(en:true)
  if ok(g("registration_en")){row([#strong[Clinical Trial Registry:] #g("registration_en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  let contact=if ok(g("corresponding")){g("corresponding")}else{
    let a=authors.find(x=>x.at("corresponding",default:false))
    if a!=none{[#a.name#if a.affiliation_list.len()>0{[，#a.affiliation_list.first().name]}
      #if ok(a.at("email",default:none)){[，Email: #a.email]}]}
  }
  if named and (ok(g("funding")) or ok(contact)){
    place(bottom,float:true,clearance:16pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if ok(g("funding")){row([#strong[基金项目：]#g("funding")],fs:9pt,pitch:13pt)}
      if ok(contact){row([#strong[通信作者：]#contact],fs:9pt,pitch:13pt)}
    }))
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:9.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let mark=<ccj-deferred-end>
  let dest=<ccj-deferred-target>
  let moved(f)=f.kind in (image,table)
  let num(f)=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
  show ref:r=>context {
    if r.element!=none and r.element.func()==figure and moved(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      if found!=none{link(found.location(),[#if r.element.kind==table{[表]}else{[图]} #num(r.element)])}else{r}
    }else{r}
  }
  // Defer native figures and tables, retaining the original reference anchor and numbering.
  {
    show figure:f=>if moved(f){pdf.artifact([#metadata(none)])}else{f}
    if named and ok(g("ethics")){row([#strong[伦理审批：]#g("ethics")])}
    s("body")
    let render-appendix(doc) = context {
      let saved-headings = counter(heading).get()
      let saved-images = counter(figure.where(kind: image)).get().first()
      let saved-tables = counter(figure.where(kind: table)).get().first()
      let saved-equations = counter(math.equation).get().first()
      counter(heading).update(0)
      set heading(supplement: [附录], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
        content
      }
      if cuts.len() == 0 {
        heading(numbering: none)[附录 A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
      counter(figure.where(kind: image)).update(saved-images)
      counter(figure.where(kind: table)).update(saved-tables)
      counter(math.equation).update(saved-equations)
      counter(heading).update(saved-headings)
    }
    if ok(s("appendix")){ render-appendix(s("appendix")) }
  }
  if named and ok(g("collaborators")){row([#strong[协作组成员：]#g("collaborators")])}
  if named and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if ok(g("conflict")){row([#strong[利益冲突：]#g("conflict")])}
  if ok(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let corr=(:)
    for ln in g("reference_override").split("\n"){
      let q=ln.split("=")
      if q.len()>1 and q.first()!=""{corr.insert(q.first(),q.slice(1).join("="))}
    }
    set text(size:9.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if corr.len()>0 and slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:3pt,align:left+top,
          if e.label!=none{e.label}else{[]},
          [#par(corr.at(e.key,default:e.body))#if e.target!=none{label(e.target)}])
      }
    }else{render-bib(slots.bibliography,size:9.5pt,leading:5pt,entry-spacing:5pt)}
  }
  {
    show figure:f=>if moved(f){pdf.artifact([#metadata(none)])}else{f}
    s("tables")
    s("figures")
  }
  [#metadata(none)#mark]
  context{
    let stop=query(mark).first().location()
    let items=query(selector(figure).before(stop)).filter(moved)
    if items.len()>0{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.caption:set text(size:10pt)
      show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      set figure(gap:6pt)
      for f in items.sorted(key:f=>if f.kind==table{0}else{1}){
        [#metadata(f.location())#dest]
        if f.kind==table{
          let caption=[表 #num(f)#if f.caption!=none{h(.7em);f.caption.body}]
          let xs=f.body.at("children",default:(f.body,))
          let split=xs.len()==2 and xs.first().func()==table and xs.last().func()==(context []).func()
          let core=if split{xs.first()}else{f.body}
          block(width:100%,sticky:true,above:10pt,below:6pt,row(caption,fs:10pt,where:center))
          block(width:100%,breakable:true,core)
          if split{xs.last()}
        }else{
          let xs=f.body.at("children",default:(f.body,))
          let split=xs.len()==2 and xs.last().func()==(context []).func()
          let core=if split{xs.first()}else{f.body}
          show figure.where(kind:image):set block(sticky:split)
          let caption-number=num(f)
          figure(core,kind:image,placement:none,alt:f.alt,
            numbering:if f.numbering==none{none}else{n=>caption-number},
            caption:if f.caption==none{none}else{f.caption.body},supplement:[图])
          if split{
            set figure.caption(position:top)
            xs.last()
          }
        }
      }
    }
  }
}
