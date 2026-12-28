#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
  let frame=(width:210mm,height:297mm,margin:(top:70pt,bottom:54pt,x:56.5pt),header:context{
    set text(font:zh-serif,size:8.5pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[爆　破],text(font:latin-serif)[BLASTING],counter(page).display())
    line(length:100%,stroke:.5pt)
  },header-ascent:15%,footer:none,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:14pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      for (k,n) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","通信作者：")){
        if ok(g(k)){row([#n#g(k)],fs:8pt,pitch:12pt)}
      }
    }
  }
  let front()={
    if not blind and ok(g("doi")){row([DOI：#g("doi")],fs:8pt,pitch:12pt)}
    row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:18pt,pitch:24pt,font:zh-strong,at:center,above:9pt,below:9pt)
    row(names(),fs:11pt,pitch:15.6pt,font:zh-fangsong,at:center)
    row(addresses(),fs:9pt,pitch:13.5pt,at:center,below:8pt)
    if ok(sl("abstract")){row([#text(font:zh-strong)[摘　要：]#sl("abstract")],fs:9pt,pitch:13.5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:13.5pt)}
    if ok(g("classification")) or ok(g("doc_type")){
      row([#if ok(g("classification")){[中图分类号：#g("classification")]}#if ok(g("doc_type")){[　文献标识码：#g("doc_type")]}],fs:9pt,pitch:13.5pt)
    }
    row(g("title_en"),fs:13pt,pitch:18pt,font:latin-serif,weight:"bold",at:center,above:8pt)
    row(names(en:true),fs:10pt,pitch:14pt,font:latin-serif,at:center)
    row(addresses(en:true),fs:9pt,pitch:13.5pt,font:latin-serif,at:center,below:6pt)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:9pt,pitch:13.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,pitch:13.5pt,font:latin-serif)}
  }
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:zh-strong,size:11pt,weight:"regular")
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-strong,size:8.5pt)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:8.5pt)
  show table.cell:c=>{
    let b=c.body
    if b.func()==text and b.text.match(regex("^[-+]?\\d+(\\.\\d+)?%?$"))!=none{
      set align(right)
      c
    }else{c}
  }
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
    if f.scope=="parent"{f}else{
      let bits=f.body.fields().at("children",default:(f.body,))
      let t=bits.first()
      if t.func()!=table or f.caption==none{f}else{
        let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let tail=bits.slice(1).join()
        block(width:100%,sticky:true,above:5.1pt,below:f.gap,{
          f.caption
          row(bilingual-tail(tail,n,[Table]),fs:8.5pt,pitch:12pt,font:latin-serif,at:center)
        })
        set align(center)
        show block:set block(breakable:true)
        t
        table-note(tail)
        v(5.1pt)
      }
    }
  }
  let main={
    body
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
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
    if ok(sl("appendix")){render-appendix(sl("appendix"), bare:{heading(numbering:none)[附录]})}
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:9pt,pitch:13pt)}
    if slots.bib_entries.len()>0 or ok(sl("bibliography")){
      block(sticky:true,row([参 考 文 献],fs:9pt,pitch:13pt,font:zh-strong,at:center,above:7.8pt))
      let manual=slots.at("bib_manual",default:none)
      if ok(manual){render-bib(manual,size:8.5pt,leading:4pt,hanging-indent:18pt)}
      let translations=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let entries=slots.bib_entries.map(e=>{
        let t=translations.find(x=>x.first()==e.key)
        if e.lang=="zh" and t!=none{e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])}
        e
      })
      set text(font:zh-serif,size:8.5pt)
      oni-bib-default(entries:entries,leading:4pt)
    }
  }
  context{
    if measure(front(),width:482.3pt).height+measure(notes(),width:482.3pt).height>630pt{
      set page(..frame,columns:1)
      front()
      if ok(notes()){notes()}
      set page(..frame,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:7.8pt,front())
      if ok(notes()){place(bottom,scope:"parent",float:true,clearance:6pt,notes())}
      main
    }
  }
}
