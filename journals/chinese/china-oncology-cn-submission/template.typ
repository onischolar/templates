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
  let row(c,fs:10.5pt,pitch:12.6pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:none,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)

  let cover()={
    row([文章信息首页],font:zh-strong,fs:16pt,pitch:20pt,at:center,above:12pt,below:16pt)
    row(meta.title,fs:16pt,pitch:20pt,font:zh-strong,at:left,below:8pt)
    row(g("title_en"),fs:12pt,pitch:15pt,font:latin-serif,weight:"bold",below:8pt)
    row(names(),font:zh-serif,below:4pt)
    row(addresses(),below:4pt)
    row(names(en:true),font:latin-serif,below:4pt)
    row(addresses(en:true),font:latin-serif,below:8pt)
    for (k,n) in (
      ("author_bio","第一作者简介"),
      ("corresponding_bio","通信作者简介"),
      ("contributions","作者贡献声明"),
      ("innovation","研究问题与创新点"),
      ("conflict","利益冲突声明"),
      ("funding","基金项目"),
      ("ethics","伦理声明"),
      ("ai_use","AI辅助技术声明"),
    ){
      if ok(g(k)){row([#strong[#n：]#g(k)],above:5pt,below:5pt)}
    }
  }
  let front()={
    row(meta.title,fs:16pt,pitch:20pt,font:zh-strong,weight:"regular",at:left,above:8pt,below:8pt)
    row(names(),fs:10.5pt,pitch:12.6pt,font:zh-strong,at:left)
    row(addresses(),fs:10.5pt,pitch:12.6pt,at:left,below:6pt)
    if ok(sl("abstract")){row([#text(font:zh-strong)[［摘要］]#h(.5em)#sl("abstract")],fs:10.5pt,pitch:12.6pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[［关键词］]#h(.5em)#meta.keywords_list.join("；")],fs:10.5pt,pitch:12.6pt)}
    if ok(g("classification")){row([中图分类号：#g("classification")],fs:10.5pt,pitch:12.6pt)}
    row(g("title_en"),fs:12pt,pitch:15pt,font:latin-serif,weight:"bold",at:left,above:12pt,below:4pt)
    row(names(en:true),fs:10.5pt,pitch:12.6pt,font:latin-serif,at:left)
    row(addresses(en:true),fs:10.5pt,pitch:12.6pt,font:latin-serif,at:left,below:6pt)
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:10.5pt,pitch:12.6pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,pitch:12.6pt,font:latin-serif)}
    if not blind and ok(g("funding")){row([基金项目：#g("funding")],fs:10.5pt,pitch:12.6pt)}
    if not blind and ok(g("corresponding_bio")){row([通信作者：#g("corresponding_bio")],fs:10.5pt,pitch:12.6pt)}
    v(6pt)
  }
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading.where(level:1):h=>context{if intro and h.numbering!=none and counter(heading).get().first()==1{[]}else{h}}
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:set block(sticky:true,above:4.2pt,below:4.2pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-serif,size:9pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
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
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      block(width:100%,sticky:true,above:5.1pt,below:f.gap,{
        f.caption
        row(bilingual-tail(tail,n,[Table]),fs:10.5pt,pitch:12.6pt,font:latin-serif,at:center)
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
    if not blind and ok(g("contributions")){row([#strong[作者贡献声明：]#g("contributions")])}
    if ok(g("conflict")){row([#strong[利益冲突声明：]#g("conflict")])}
    if not blind and ok(g("ethics")){row([#strong[伦理声明：]#g("ethics")])}
    if ok(g("ai_use")){row([#strong[AI辅助技术声明：]#g("ai_use")])}
    if ok(sl("appendix")){{
      let ap-content=sl("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
    if slots.bib_entries.len()>0 or ok(sl("bibliography")){
      block(sticky:true,row([参 考 文 献],fs:10.5pt,pitch:12.6pt,font:zh-strong,at:center,above:7.8pt))
      let manual=slots.at("bib_manual",default:none)
      if ok(manual){render-bib(manual,size:10.5pt,leading:2.1pt)}
      let translations=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let entries=slots.bib_entries.map(e=>{
        let t=translations.find(x=>x.first()==e.key)
        if e.lang=="zh" and t!=none{e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])}
        e
      })
      set text(font:zh-serif,size:10.5pt)
      oni-bib-default(entries:entries,leading:2.1pt)
    }
  }
  if not blind and (authors.len()>0 or (g("author_bio"),g("corresponding_bio"),g("contributions"),g("innovation"),g("conflict"),g("funding"),g("ethics"),g("ai_use")).any(ok)){
    cover()
    pagebreak()
  }
  front()
  main
}
