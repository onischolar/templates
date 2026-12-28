#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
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
    [#name#if numbers.len()>0{super(numbers.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let row(c,fs:9pt,pitch:13.8pt,where:left,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:where==left,leading:pitch - fs,spacing:pitch - fs)
    align(where,c)
  })
  let contact=if p(get("corresponding")){get("corresponding")}else{au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,top:70.9pt,bottom:70.9pt),header:context{
    let n=counter(page).get().first()
    if n>1{
      set text(font:zh-serif,size:9pt)
      grid(columns:(1fr,auto,1fr),align:(left,center,right),if calc.odd(n){[·#(n)·]}else{[]},[天 然 气 工 业],if calc.even(n){[·#(n)·]}else{[]})
      line(length:100%,stroke:.5pt)
    }
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8.8pt,spacing:8.8pt)
  set footnote.entry(separator:line(length:50%,stroke:.45pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let zh-sections=(("objective-zh","目的"),("methods-zh","方法"),("results-zh","结果"),("conclusions-zh","结论"))
  let en-sections=(("objective","Objective"),("methods","Methods"),("results","Results"),("conclusions","Conclusion"))
  if p(get("highlights")){row([#text(font:zh-sans)[本文亮点/创新性：]#get("highlights")],fs:12pt,pitch:19.3pt,below:12pt)}
  row(meta.title,fs:22pt,pitch:28pt,where:center,font:zh-sans,below:16pt)
  if au.len()>0{
    row(au.map(a=>{
      let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
      [#if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
    }).join("　"),fs:14pt,pitch:19.3pt,where:center,font:zh-fangsong,below:8pt)
  }
  if units.len()>0{row(units.enumerate().map(((i,u))=>[#(i+1). #u]).join("　"),fs:9pt,pitch:16.55pt,where:center,below:9pt)}
  if p(slot("abstract")) or zh-sections.any(q=>p(slot(q.first()))){
    row([#text(font:zh-sans)[摘要：]#slot("abstract")],fs:9pt,pitch:16.55pt,font:zh-fangsong)
    for q in zh-sections{if p(slot(q.first())){row([#text(font:zh-sans)[#(q.last()+ "：")]#slot(q.first())],fs:9pt,pitch:16.55pt,font:zh-fangsong)}}
  }
  if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:16.55pt,font:zh-fangsong)}
  if p(get("doi")){row([DOI：#get("doi")],fs:9pt,pitch:16.55pt,font:zh-fangsong)}
  if p(get("title_en")){row(get("title_en"),fs:14pt,pitch:20pt,where:center,font:latin-serif,weight:"bold",above:10pt,below:8pt)}
  let en=au.filter(a=>p(a.at("name_en",default:none)))
  if en.len()>0{row(en.map(fmt).join("　"),fs:11pt,pitch:16.55pt,where:center,font:latin-serif)}
  if units.any(u=>p(trans(u))){row(units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[#(i+1). #trans(u)]).join(linebreak()),fs:9pt,pitch:16.55pt,where:center,font:latin-serif,below:6pt)}
  if p(slot("abstract-en")) or en-sections.any(q=>p(slot(q.first()))){
    row([#strong[Abstract:] #slot("abstract-en")],fs:9pt,pitch:16.55pt,font:latin-serif)
    for q in en-sections{if p(slot(q.first())){row([#strong[#q.last()] #slot(q.first())],fs:9pt,pitch:16.55pt,font:latin-serif)}}
  }
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],fs:9pt,pitch:16.55pt,font:latin-serif)}
  if named and p(get("funding")){row([#text(font:zh-sans)[基金项目：]#get("funding")],fs:9pt,pitch:16.55pt)}
  if p(slot("body")) or p(slot("appendix")) or p(slot("bibliography")) or slots.bib_entries.len()>0{pagebreak(weak:true)}
  let body=slot("body"); set heading(numbering:(..ns)=>{let n=ns.pos();numbering("1.1.1.1",n.first() - 1,..n.slice(1))})
  show heading:set block(sticky:true,above:8.8pt,below:8.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt)
  show heading.where(level:1):set text(font:zh-sans,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em)); show figure.caption:set text(size:9pt)
  show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    show grid: g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2 {f}
    else{
      let tail=parts.slice(1).join(); let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let b=block(width:100%,above:10pt,below:10pt,{
        align(center,panel);v(4pt);f.caption
        align(center,text(font:latin-serif,size:9pt,eng))
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,b)}else{b}
    }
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
  set table(stroke:none,align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      let widths=if t.columns.all(x=>x==auto){t.columns.enumerate().map(((i,c))=>if i==0{2fr}else{1fr})}else{t.columns}
      table(columns:widths,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  body
  if p(slot("appendix")){render-appendix(slot("appendix"))}
  if named and p(slot("acknowledgements")){row([#text(font:zh-sans)[致谢：]#slot("acknowledgements")],fs:9pt,pitch:16.55pt)}
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:10pt,below:8pt,align(center,text(font:zh-sans,size:9pt,weight:"bold")[参 考 文 献]))
    let parse-edits(k)={
      let result=(:)
      if p(get(k)){for ln in get(k).split("\n"){let q=ln.split("=");if q.len()>1 and q.first()!=""{result.insert(q.first(),q.slice(1).join("="))}}}
      result
    }
    let tr=parse-edits("translated_refs");let edited=parse-edits("references_edited")
    set text(size:9pt);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(1.8em,1fr),column-gutter:.3em,align:left+top,
          if e.label!=none{e.label}else{[]},
          {
            [#par(if p(edited.at(e.key,default:none)){edited.at(e.key)}else{e.body})#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){par(text(font:latin-serif,tr.at(e.key)))}
          })
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  if named{
    for (k,lab) in (("first_bio","作者简介"),("corresponding_bio","通信作者简介"),("received_date","收稿日期"),("revised_date","修改回稿日期")){
      if p(get(k)){row([#text(font:zh-sans)[#(lab+"：")]#get(k)],fs:9pt,pitch:16.55pt,above:4pt)}
    }
    if p(contact){row([#strong[通信作者：]#contact],fs:9pt,pitch:16.55pt)}
  }
}
