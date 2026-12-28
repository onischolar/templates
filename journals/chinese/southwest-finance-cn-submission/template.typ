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
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    let caption=block(width:100%,sticky:p.above,{
      set text(font:zh-strong,size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,justify:false)
      set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;caption;p.body}else{p.body;caption}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(font:zh-serif,size:8pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let unit-en(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a).len()>0{super(ids(a).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[　]})
  let frame=(paper:"a4",margin:(x:24pt+12mm,y:22mm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:18pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let row(c,fs:9.5pt,face:zh-kai,gap:2pt,pitch:15.2pt,indent:0pt,where:left,inset:0pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,inset:(x:inset),above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let metadata=(
    ("classification","中图分类号"),
    ("document_code","文献标识码"),
    ("article_number","文章编号"),
  ).filter(((k,_))=>has(get(k))).map(((k,l))=>[#l：#get(k)]).join([　　])
  let front={
    row(meta.title,fs:19pt,face:zh-strong,pitch:26pt,weight:"bold",where:center,gap:8pt,sticky:true)
    if has(get("subtitle")){row([——#get("subtitle")],fs:13pt,face:zh-strong,pitch:20pt,weight:"bold",where:center,gap:4pt,sticky:true)}
    if has(names()){row(names(),fs:11pt,where:center,pitch:16pt,gap:5pt,sticky:units.len()>0)}
    for (i,u) in units.enumerate(){row([#if units.len()>1{[#(i+1). ]}#u.name],fs:10.5pt,where:center,pitch:16pt,gap:0pt)}
    if has(slot("abstract")) or meta.keywords_list.len()>0{
      block(width:100%,inset:(x:21pt),above:7pt,below:5pt,{
        line(length:100%,stroke:.45pt)
        if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],indent:2em)}
        if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],indent:2em)}
        line(length:100%,stroke:.45pt)
      })
    }
    if has(metadata){row(metadata,inset:21pt,indent:2em)}
    if not meta.is_blind{
      if has(get("funding")){row([#text(font:zh-strong)[基金项目：]#get("funding")],inset:21pt,indent:2em)}
      if has(get("author_profile")){row([#text(font:zh-strong)[作者简介：]#get("author_profile")],inset:21pt,indent:2em)}
      if has(get("corresponding")){row([#text(font:zh-strong)[联系人：]#get("corresponding")],inset:21pt,indent:2em)}
      for a in authors.filter(a=>has(a.at("email",default:""))){
        row([#a.name　E-mail: #a.email],inset:21pt,indent:2em)
      }
    }
  }
  context{
    let w=479.3pt
    if measure(front,width:w).height < 610pt{
      place(top,scope:"parent",float:true,clearance:12pt,front)
    }else{
      set page(..frame,columns:1)
      front
    }
  }
  show footnote.entry:set text(font:zh-serif,size:8.5pt,top-edge:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    if ns.len()==1{numbering("一、",ns.last())}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,top-edge:14pt)
  show heading.where(level:2):set text(size:12pt,top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){
    row([致谢：#slot("acknowledgements")],fs:10.5pt,face:zh-serif,pitch:17.5pt)
  }
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:8pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
    {
      set par(justify:false)
      render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
    }
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    row(get("title_en"),fs:11pt,face:latin-serif,where:center,weight:"bold",gap:5pt,pitch:16pt,sticky:true)
    row(names(en:true),fs:10pt,face:latin-serif,where:center,pitch:15.2pt,sticky:true)
    for (i,u) in units.enumerate(){
      if unit-en(u)!=none{row([#if units.len()>1{[#(i+1). ]}#unit-en(u).name_en],face:latin-serif,where:center,pitch:15.2pt)}
    }
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
