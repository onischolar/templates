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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=zh-sans
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(n=>n==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let row(c,fs:10.5pt,pitch:14.5pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let fullw=473.28pt
  let frame=(paper:"a4",margin:(x:61pt,top:82pt,bottom:69pt),numbering:none,header:context{
    set text(font:cn,size:10pt)
    let n=counter(page).get().first()
    let title=if ok(g("short_title")){g("short_title")}else{meta.title}
    if n==1 or calc.rem(n,2)==0{
      align(center,[贵州民族研究])
    }else{
      let label=[#if not blind and authors.len()>0{authors.map(a=>a.name).join(" ")+"："}#title]
      align(center,if measure(label).width<=fullw{label}else if measure(title).width<=fullw{title}else{[贵州民族研究]})
    }
    line(length:100%,stroke:.45pt)
  },footer:context{
    let n=counter(page).get().first()
    align(if calc.rem(n,2)==1{right}else{left},text(font:cn,size:10.3pt)[·#(n)·])
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:20pt)
  set text(font:cn,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20.6pt,all:true),leading:6.15pt,spacing:6.15pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em);show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em);show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:10pt,gap:4pt)
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let note-fields=(("received_date","收稿日期："),("funding","基金项目："),("author_bio","[作者] "),("corresponding_bio","通讯作者："),("contact","联系方式："))
  let notes=if not blind{note-fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])}else{()}
  let note-panel=if notes.len()>0{block(width:100%,{
    set text(font:cn,size:7.8pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:15.6pt,all:true),leading:4.5pt,spacing:4.5pt)
    line(length:49mm,stroke:.45pt);v(3pt)
    notes.join(linebreak())
  })}else{[]}
  let unit-rows(en:false)={
    let eligible=units.filter(u=>not en or translated(u)!=none)
    for (i,u) in eligible.enumerate(){
      let val=if en{translated(u).name_en}else{u}
      row([#if i==0{[（]}#if units.len()>1{[#num(u). ]}#val#if i==eligible.len()-1{[）]}else{[；]}],fs:if en{8.8pt}else{10.3pt},pitch:if en{21.8pt}else{28.9pt},font:if en{latin-serif}else{cn});if i < eligible.len() - 1{v(if en{12pt}else{18pt})}
    }
  }
  let front()=block(width:100%,{
    let t=meta.title
    let w=measure(text(font:hei,size:27.4pt,t)).width
    let target=if w>fullw{calc.min(fullw,w/calc.ceil(w/fullw)+33pt)}else if t.clusters().len()>14 {calc.min(fullw,w/2+42pt)}else{fullw}
    v(20pt);align(center,block(width:target,sticky:true,{
      row([#t],fs:27.4pt,pitch:49.2pt,font:hei)
    }))
    v(22pt)
    if authors.len()>0{row(names(),fs:13.7pt,pitch:20pt,font:zh-kai,below:16pt);unit-rows()}
    if ok(s("abstract")){row([#text(font:hei,weight:"bold")[摘要：]#s("abstract")],fs:8.8pt,pitch:14.7pt,font:zh-kai,at:left,indent:17.6pt,above:25pt)}
    if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:8.8pt,pitch:14.7pt,font:zh-kai,at:left,indent:17.6pt)}
    if ok(g("classification")) or ok(g("document_code")) or ok(g("article_number")){
      row([#if ok(g("classification")){[中图分类号：#g("classification")#h(.7em)]}#if ok(g("document_code")){[文献标识码：#g("document_code")#h(.7em)]}#if ok(g("article_number")){[文章编号：#g("article_number")]}],fs:8.8pt,pitch:14.7pt,font:hei,at:left,indent:17.6pt)
    }
    if ok(g("doi")){row([DOI编号：#g("doi")],fs:8.8pt,pitch:14.7pt,font:hei,at:left,indent:17.6pt)}
    if ok(g("title_en")){row(g("title_en"),fs:13.7pt,pitch:28pt,font:latin-serif,weight:"bold",above:25pt,below:10pt)}
    if authors.any(a=>ok(a.at("name_en",default:""))){row(names(en:true),fs:13.7pt,pitch:21pt,font:latin-serif,below:8pt);unit-rows(en:true)}
    if ok(s("abstract-en")){row([#strong[Abstract：]#s("abstract-en")],fs:8.8pt,pitch:14.55pt,font:latin-serif+zh-serif,at:left,indent:17.6pt,above:19pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words：]#meta.keywords_en_list.join("; ")],fs:8.8pt,pitch:14.55pt,font:latin-serif,at:left,indent:17.6pt)}
    v(8pt)
  })
  let body=s("body");let first=body.fields().at("children",default:(body,)).find(x=>x.func()==heading)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction])
  let hnum(..nums)={
    let ns=nums.pos()
    if ns.len()==1{let n=ns.first() - (if intro{1}else{0});if n>0{numbering("一、",n)}else{[]}}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  }
  set heading(numbering:hnum)
  show heading:it=>context{
    if intro and it.supplement!=[附录] and it.level==1 and it.numbering!=none and counter(heading).get().first()==1{[]}
    else{
      block(width:100%,above:6.15pt,below:6.15pt,sticky:true,{
        set text(font:if it.level==2{zh-kai}else if it.level==1{hei}else{cn},size:10.3pt,weight:if it.level==1{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:(amount:if it.level==2{17.4pt}else{20.6pt},all:true),leading:6.15pt,spacing:6.15pt,justify:false)
        if it.numbering!=none{numbering(it.numbering,..counter(heading).get());h(.15em)}
        it.body
      })
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt);show figure.where(kind:image):set figure(supplement:[图]);show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure(gap:6pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top);show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:9pt);show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={
    show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]}
    tail
  }
  let table-note(tail)={show block:x=>if x.body.func()==align{x};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let token=("ges-table",f.location())
      let head=t.children.at(0,default:none)
      let header=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
        let anchor=query(metadata).find(x=>x.value==token)
        if anchor!=none and here().page()>anchor.location().page(){
          block(width:100%,above:0pt,below:0pt,{
            text(font:cn,size:9pt)[表#n（续）]
            linebreak()
            text(font:latin-serif,size:8.5pt)[Table #n, Continued]
            v(4pt)
          })
        }
      })
      let rendered={
        block(width:100%,sticky:true,above:15.6pt,below:f.gap,{metadata(token);f.caption;row(bilingual-tail(tail,n,[Table]),fs:8.5pt,pitch:13pt,font:latin-serif)})
        align(center,{
          show block:set block(breakable:true)
          if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
            table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,table.header(header,table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
          }else{t}
        })
        table-note(tail)
        v(15.6pt)
      }
      if f.placement!=none and f.scope=="parent"{
        if measure(block(width:fullw,rendered)).height>690pt{set page(columns:1);rendered}
        else{place(top,scope:"parent",float:true,clearance:4pt,block(width:100%,breakable:false,rendered));place.flush()}
      }else{rendered}
    }
  }
  show figure.where(kind:image):set block(above:14.5pt,below:14.5pt)
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let parts=align(center,{
        bits.first()
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:8.5pt,pitch:13pt,font:latin-serif)
        table-note(tail)
      })
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,parts)}else{parts}
    }
  }
  let main={
    body
    if ok(s("appendix")){render-appendix(s("appendix"))}
    if not blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],at:left,above:8pt)}
    if slots.bib_entries.len()>0 or s("bibliography") not in (none,[],[ ]){
      block(sticky:true,above:10pt,below:4pt,{
        line(length:35%,stroke:.45pt)
        row([参考文献：],font:hei,fs:10.3pt,pitch:16.45pt,weight:"bold",at:left,indent:20.6pt)
      })
      let manual=(slots.at("bib_manual", default: none))
      set text(font:zh-fangsong,size:8.8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:17.6pt,all:true),leading:6.15pt,spacing:6.15pt,justify:true)
      if ok(manual){manual}
      let overrides=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      for e in slots.bib_entries{
        let exact=overrides.find(x=>x.first()==e.key)
        let val=if exact!=none{exact.last()}else{e.body}
        [#block(width:100%,breakable:true,above:0pt,below:6.15pt,{if e.label!=none{e.label;h(.3em)};val})#if e.target!=none{label(e.target)}]
      }
    }
  }
  context{
  place(top,scope:"parent",float:true,clearance:12pt,front())
  if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:7pt,note-panel)}
  main
  }
}
