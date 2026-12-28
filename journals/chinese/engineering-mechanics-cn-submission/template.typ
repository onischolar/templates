#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(width:595.3pt,height:842pt,margin:(x:57pt,top:76pt,bottom:65pt),header:context{
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,spacing:3pt)
    if here().page()==1{
      row([工 程 力 学],fs:10.5pt,pitch:13.5pt,at:center)
      row([ENGINEERING MECHANICS],fs:9pt,pitch:12pt,font:latin-serif,at:center)
      v(2pt)
      line(length:100%,stroke:.6pt)
      v(1.5pt)
      line(length:100%,stroke:.35pt)
    }else{
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),
        if calc.odd(here().page()){[]}else{counter(page).display()},
        [工 程 力 学],if calc.odd(here().page()){counter(page).display()}else{[]})
      line(length:100%,stroke:.5pt)
    }
  },header-ascent:25%,footer:none)
  set page(..frame,columns:2)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.69pt,spacing:5.69pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let front()={
    row(meta.title,fs:22pt,pitch:30pt,font:zh-strong,weight:"regular",at:center,above:15pt,below:15pt)
    row(names(),fs:14pt,pitch:21pt,font:zh-serif,at:center)
    row(addresses(),fs:7.5pt,pitch:13pt,font:zh-serif,at:center,below:10pt)
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘 要：]#sl("abstract")],fs:9pt,pitch:15.1pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15.1pt)}
    let codes=(("classification","中图分类号："),("document_code","文献标志码：")).filter(pair=>ok(g(pair.first())))
    if codes.len()>0{row(codes.map(((k,n))=>[#text(font:zh-strong,n)#g(k)]).join(h(1em)),fs:9pt,pitch:15.1pt,below:8pt)}
    v(8pt)
  }
  let notes()={
    if not blind{
      if (g("funding"),g("author_bio"),g("corresponding_bio")).any(ok){line(length:26%,stroke:.5pt)}
      let dates=(("received_date","收稿日期："),("revised_date","修改日期：")).filter(pair=>ok(g(pair.first())))
      if dates.len()>0{row(dates.map(((k,n))=>[#n#g(k)]).join(h(1em)),fs:7.5pt,pitch:11pt)}
      for (k,n) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","通讯作者：")){
        if ok(g(k)){row([#n#g(k)],fs:7.5pt,pitch:11pt)}
      }
    }
  }
  let english()={
    row(upper(g("title_en")),fs:14pt,pitch:19.5pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:8pt)
    row(names(en:true),fs:10.5pt,pitch:16.2pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:7.5pt,pitch:12pt,font:latin-serif,at:center,below:8pt)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:16.19pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:16.19pt,font:latin-serif)}
  }
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:zh-strong,size:14pt,weight:"regular")
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.69pt,spacing:5.69pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6.0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:7.5pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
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
    if t.func()!=table or f.caption==none or (f.scope=="parent" and f.placement!=none){f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      block(width:100%,sticky:true,above:5.1pt,below:f.gap,{
        f.caption
        row(bilingual-tail(tail,n,[Table]),fs:9pt,pitch:12pt,font:latin-serif,at:center)
      })
      set align(center)
      show block:set block(breakable:true)
      t
      table-note(tail)
      v(5.1pt)
    }
  }
  let main={
    sl("body")
    if ok(sl("appendix")){render-appendix(sl("appendix"))}
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
    if slots.bib_entries.len()>0 or ok(sl("bibliography")){
      block(sticky:true,row([参 考 文 献],fs:9pt,pitch:12pt,font:zh-strong,at:center,above:7.8pt))
      let manual=slots.at("bib_manual",default:none)
      if ok(manual){render-bib(manual,size:9pt,leading:3pt)}
      let translations=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let entries=slots.bib_entries.map(e=>{
        let t=translations.find(x=>x.first()==e.key)
        if e.lang in ("zh","ja","ko") and t!=none{
          let language-note=(zh:"(in Chinese)",ja:"(in Japanese)",ko:"(in Korean)").at(e.lang)
          let trans=t.last()
          e.insert("body",[#e.body#linebreak()#text(trans,font:latin-serif)#if not trans.contains(language-note){[#h(.3em)#text(language-note,font:latin-serif)]}])
        }
        e
      })
      set text(font:zh-serif,size:9pt)
      oni-bib-default(entries:entries,leading:3pt)
    }
  }
  let full-front()=block(width:100%,inset:(x:22.68pt),{front();english()})
  context{
    if measure(full-front(),width:481.3pt).height+measure(notes(),width:481.3pt).height+13pt>701pt{
      set page(..frame,columns:1)
      full-front()
      if ok(notes()){notes()}
      set page(..frame,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,full-front())
      if ok(notes()){place(bottom,scope:"parent",float:true,clearance:6pt,notes())}
      main
    }
  }
}
