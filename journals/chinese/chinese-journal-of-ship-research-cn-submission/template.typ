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
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let cn=zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let fang=zh-fangsong
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    let contact=g("corresponding_author").split(regex("[;；]"))
    let mark=ok(a.name) and (a.name in contact or name in contact)
    if ok(name){[#name#if mark or (units.len()>1 and idx.len()>0){super((if mark{"*"}else{""})+(if units.len()>1{idx.join(",")}else{""}))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let row(c,fs:10.5pt,pitch:16pt,font:cn,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let addresses(en:false)={
    let actual=units.filter(u=>not en or translated(u)!=none)
    for (i,n) in actual.enumerate(){
      let addr=if en{translated(n).name_en}else{n}
      row([#if units.len()>1{[#num(n). ]}#addr],fs:if en{9pt}else{10.5pt},pitch:16pt,font:if en{latin-serif}else{fang},at:center)
      
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:65.2pt,top:70.9pt,bottom:48.2pt),numbering:none,footer:none,header-ascent:9%,
    header:{set text(font:cn,size:10.5pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt);align(center,{[中 国 舰 船 研 究];linebreak();text(font:latin-serif,size:9pt)[Chinese Journal of Ship Research]});line(length:100%,stroke:.7pt)})
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:44mm,stroke:.5pt),clearance:9pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let fields=(("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_bio","*通信作者："))
  let notes=if blind{()}else{fields.filter(x=>ok(g(x.first()))).map(x=>[#x.last()#g(x.first())])+(if ok(g("corresponding_author")) and not ok(g("corresponding_bio")){([#text("*")通信作者：#g("corresponding_author")],)}else{()})}
  {
    v(16pt)
    block(sticky:true,row([作者自评推荐表],font:hei,fs:14pt,pitch:19pt,weight:"bold",at:center))
    block(sticky:true,row([（供审稿专家核实参考）],font:hei,fs:10.5pt,pitch:16pt,weight:"bold",at:center,below:6pt))
    {
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
      let value(k)=if ok(g(k)){g(k).split("\n").map(p=>par(p)).join()}else{[]}
      table(columns:(70pt,1fr),stroke:.5pt,inset:6pt,align:(center+top,left+top),
        text(font:hei,size:12pt,weight:"bold")[本文主要创新点：],value("innovation"),
        text(font:hei,size:12pt,weight:"bold")[备注：],if blind{[]}else{value("review_remarks")})
    }
    v(16pt)
  }
  context{
    let front={
  row(meta.title,fs:18pt,pitch:24pt,font:hei,at:center,above:8pt,below:8pt)
  if authors.len()>0{row(names(),fs:14pt,pitch:19pt,font:kai,at:center,below:6pt)}
  if units.len()>0{addresses()}
    }
    if measure(front,width:465pt).height>680pt{front}else{block(width:100%,breakable:false,sticky:true,front)}
  }
  if ok(sl("abstract")){row([#text(font:hei)[摘  要：]#{show regex("【(目的|方法|结果|结论)】"):x=>text(font:hei,x);sl("abstract")}],fs:9pt,pitch:16pt,font:kai,above:10pt)}
  if meta.keywords_list.len()>0{row([#text(font:hei)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:16pt)}
  if ok(g("classification")) or ok(g("document_code")){
    row([#if ok(g("classification")){[#text(font:hei)[中图分类号：]#g("classification")#h(1em)]}#if ok(g("document_code")){[#text(font:hei)[文献标志码：]#g("document_code")]}],fs:9pt,pitch:16pt)
  }
  if ok(g("title_en")) or ok(sl("abstract-en")){
    context{
      let front={
    row(g("title_en"),fs:15pt,pitch:20pt,font:latin-serif,at:center,above:12pt,below:5pt)
    if authors.any(a=>ok(a.at("name_en",default:""))){row(names(en:true),fs:9pt,pitch:16pt,font:latin-serif,style:"italic",at:center);addresses(en:true)}
      }
      if measure(front,width:465pt).height>680pt{front}else{block(width:100%,breakable:false,sticky:true,front)}
    }
    if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:9pt,pitch:16pt,font:latin-serif,above:6pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:9pt,pitch:16pt,font:latin-serif)}
  }
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  v(8pt)
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([前言],[引言],[绪论],[Introduction])
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:hei,size:16pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
  show heading.where(level:2):set text(size:12pt);show heading.where(level:3):set text(size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:1.5pt))
  show table.cell:set text(font:cn,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:1.5pt)),stroke:none,
        table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  let bilingual-tail(tail,n,kind)={show block:x=>if x.body.func()!=align{[#kind#h(.3em)#n#h(.6em)#x.body]};tail}
  let table-note(tail)={show block:x=>if x.body.func()==align{set text(font:cn,size:7.5pt/0.85);set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false);x.body};tail}
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,));let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()));let tail=bits.slice(1).join()
      let token=("cjsr-table",f.location());let head=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:15.6pt,below:f.gap,{
        metadata(token);text(font:hei,f.caption)
        row(bilingual-tail(tail,n,[Table]),fs:9pt,pitch:16pt,font:latin-serif,at:center)
      })
      align(center,{
        show block:set block(breakable:true)
        if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
          let cont=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,align:center,context{
            let anchor=query(metadata).find(x=>x.value==token)
            if anchor!=none and here().page()>anchor.location().page(){
              block(width:100%,above:0pt,below:0pt,{
                text(font:cn,size:9pt)[表#n（续）];linebreak()
                text(font:latin-serif,size:9pt)[Table #n, Continued];v(4pt)
              })
            }
          })
          table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:1.5pt)),stroke:none,
            table.header(cont,table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)),
            ..t.children.slice(1),table.hline(stroke:1pt))
        }else{t}
      })
      table-note(tail);v(15.6pt)
    }
  }
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()));let tail=bits.slice(1).join()
      let notes=table-note(tail)
      let caps={f.caption;row(bilingual-tail(tail,n,[Fig.]),fs:9pt,pitch:16pt,font:latin-serif,at:center)}
      block(width:100%,above:15.6pt,below:15.6pt,align(center,{
        bits.first();v(f.gap);caps;notes
      }))
    }
  }
  body
  if ok(sl("appendix")){render-appendix(sl("appendix"))}
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],above:12pt)}
  if slots.bib_entries.len()>0 or ok(sl("bibliography")){
    block(sticky:true,row([参考文献：],fs:9pt,pitch:12pt,font:hei,weight:"bold",above:10pt,below:5pt))
    let manual=slots.at("bib_manual",default:none)
    if ok(manual){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:18pt)}
    let tr=g("references_en").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    let exact=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
    for e in slots.bib_entries{
      let v=exact.find(x=>x.first()==e.key)
      set text(font:cn,size:7.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      let content={if v!=none{v.last()}else{e.body};let translated=tr.find(x=>x.first()==e.key);if translated!=none{linebreak();translated.last()}}
      [#block(width:100%,breakable:true,above:0pt,below:4.5pt,{if e.label==none{set par(hanging-indent:18pt);content}else{grid(columns:(18pt,1fr),align:left+top,e.label,content)}})#if e.target!=none{label(e.target)}]
    }
  }
}
