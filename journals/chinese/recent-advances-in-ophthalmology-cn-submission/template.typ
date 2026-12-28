
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let named=not meta.is_blind; let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:""); let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw=au.map(a=>a.affiliation_list).flatten(); let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let fmt(a)={
    let parts=a.name_en.split(" ");let name=if parts.len()>1{upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en}
    let numbers=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  let frame=(paper:"a4",margin:(x:54pt,top:67pt,bottom:71pt),numbering:"1",number-align:center+bottom,footer-descent:35%)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(..frame,columns:1)
  set columns(gutter:21.4pt)
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3.4pt,spacing:3.4pt)
  set footnote.entry(separator:line(length:60%,stroke:.45pt),gap:3pt,clearance:10pt); show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt)
  let zh-sections=(("objective-zh","目的"),("methods-zh","方法"),("results-zh","结果"),("conclusions-zh","结论"))
  let en-sections=(("objective","Objective"),("methods","Methods"),("results","Results"),("conclusions","Conclusion"))
  let cover=named and (au.len()>0 or ("first_bio","corresponding_bio","corresponding","funding","contact_phone","prior_presentation","author_contributions","conflict").any(k=>p(get(k))) or p(slot("acknowledgements")))
  let category=(research:"实验研究",applied:"应用研究",review:"文献综述")
  let front=block(width:100%,{
    if not cover{row(meta.title,fs:17pt,pitch:22pt,where:left,font:zh-sans,weight:"bold",below:9pt)}
    if not cover and p(get("article_kind")){row(category.at(get("article_kind"),default:""),fs:8.8pt,pitch:12pt,where:right,font:zh-sans)}
    if p(slot("abstract")) or zh-sections.any(q=>p(slot(q.first()))){
      if p(slot("abstract")){row([#text(font:zh-sans)[摘要：]#slot("abstract")],fs:10.3pt,pitch:13.7pt)}
      for q in zh-sections{if p(slot(q.first())){row([#text(font:zh-sans)[#q.last()]　#slot(q.first())],fs:10.3pt,pitch:13.7pt)}}
    }
    if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],fs:10.3pt,pitch:13.7pt)}
    if p(get("clc")) or p(get("document_code")) or p(get("doi")){row([#if p(get("clc")){[中图分类号：#get("clc")]}#if p(get("document_code")){[#if p(get("clc")){[　　]}文献标识码：#get("document_code")]}#if p(get("doi")){[　　DOI: #get("doi")]}],fs:8.8pt,pitch:12.5pt)}
    if not cover and p(get("highlights")){row([#strong[论文亮点：]#get("highlights")],fs:10.3pt,pitch:13.7pt)}
  })
  let field(k,v)=if p(v){row([#strong(k)#v],fs:10.3pt,pitch:15.6pt,above:4pt)}
  if cover{
    if p(get("article_kind")){row(category.at(get("article_kind"),default:""),fs:8.8pt,pitch:12pt,where:right,font:zh-sans)}
    row(meta.title,fs:17pt,pitch:22pt,where:left,font:zh-sans,weight:"bold",below:14pt)
    if au.len()>0{row(au.map(a=>a.name).join("　"),fs:11.8pt,pitch:15.6pt,where:left,below:14pt)}
    field([第一作者简介：],get("first_bio"))
    field([通信作者简介：],get("corresponding_bio"))
    field([通信作者：],contact)
    field([联系电话：],get("contact_phone"))
    field([论文亮点：],get("highlights"))
    field([基金项目：],get("funding"))
    field([附注：],get("prior_presentation"))
    field([作者贡献：],get("author_contributions"))
    field([利益冲突：],get("conflict"))
    if p(slot("acknowledgements")){field([致谢：],slot("acknowledgements"))}
    if units.len()>0{
      v(1fr)
      for u in units{
        let a=au.filter(x=>x.affiliation_list.any(y=>y.name==u)).map(x=>x.name)
        row([#u#if a.len()>0{[（#a.join("，")）]}],fs:10.3pt,pitch:15.6pt)
      }
    }
    pagebreak(weak:true)
  }
  set page(..frame,columns:2)
  context {
    if measure(front,width:487.2pt).height > 625pt{
      set page(..frame,columns:1)
      front
      set page(..frame,columns:2)
    }else{place(top,scope:"parent",float:true,clearance:10pt,front)}
  }
  let body=slot("body"); set heading(numbering:"1.1.1.1")
  show heading:set block(sticky:true,above:5pt,below:4pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:4):set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:11.8pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em)); show figure.caption:set text(size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):set block(above:10pt,below:10pt)
  show figure.where(kind:image):f=>context{
    let no=if f.caption==none{none}else{numbering(f.numbering,..f.caption.counter.at(f.location()))}
    show block.where(above:.35em):b=>if b.body.func()==align{b}else{
      if no==none{b}else{align(center,text(font:latin-serif,size:9pt,[Fig. #no #b.body]))}
    }
    f
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join(); let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Tab. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:9pt,eng))})
      if f.scope=="parent" and f.placement!=none{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))
      }else{
        show block:set block(breakable:true)
        head;t;note;v(8pt)
      }
    }
  }
  set table(stroke:none,align:center,inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  show heading.where(level:2):it=>context{
    let next=query(selector(heading).after(it.location())).first(default:none)
    let n=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    if next==none or next.depth<=2{
      [#text(font:zh-serif,weight:"regular")[#n#h(.6em)#it.body]#h(2em)]
    }else{block(width:100%,sticky:true,above:5pt,below:4pt,{
      set par(first-line-indent:0pt,justify:false)
      [#n#h(.6em)#it.body]
    })}
  }
  let main={oni-run-in-headings(body,levels:(2,))
  let render-appendix(doc) = {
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
  }
  if p(slot("appendix")){ render-appendix(slot("appendix")) }
  if not cover and p(get("conflict")){row([#strong[利益冲突：]#get("conflict")],fs:10.3pt,pitch:13.7pt)}
  }
  let back={if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(left,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献：]))
    let parse-edits(k)={
      let result=(:)
      if p(get(k)){for ln in get(k).split("\n"){let q=ln.split("=");if q.len()>1 and q.first()!=""{result.insert(q.first(),q.slice(1).join("="))}}}
      result
    }
    let tr=parse-edits("translated_refs");let edited=parse-edits("references_edited")
    set text(size:7.8pt);set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(if p(edited.at(e.key,default:none)){edited.at(e.key)}else{e.body})#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){par(text(font:latin-serif,tr.at(e.key)))}
          })
      }
    }else{render-bib(slots.bibliography,size:7.8pt,leading:1.5pt,entry-spacing:1.5pt)}
  }}
  main;back
  let english={
    if p(get("title_en")){row(get("title_en"),fs:13.7pt,pitch:18pt,weight:"bold",where:left,font:latin-serif,above:10pt,below:8pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>fmt(a)).join(", "),fs:10.3pt,pitch:13.7pt,where:left,font:latin-serif)}
    if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#trans(u)]).join(linebreak()),fs:8.8pt,pitch:12.5pt,where:left,font:latin-serif,below:6pt)}
    if named{
      let corr=en.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name_en#if p(a.at("email",default:none)){[, #a.email]}])
      if corr.len()>0{row([#strong[Corresponding author:] #corr.join("; ")],fs:8.8pt,pitch:12.5pt,font:latin-serif)}
    }
    if p(slot("abstract-en")) or en-sections.any(q=>p(slot(q.first()))){
      row([#strong[Abstract] #slot("abstract-en")],fs:8.8pt,pitch:11.65pt,font:latin-serif)
      for q in en-sections{if p(slot(q.first())){row([#strong[#q.last()]　#slot(q.first())],fs:8.8pt,pitch:11.65pt,font:latin-serif)}}
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:8.8pt,pitch:11.65pt,font:latin-serif,above:6pt)}
  }
  if p(english){place(bottom,scope:"parent",float:true,clearance:8pt,english)}
}
