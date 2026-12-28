#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(v)=v not in (none,[], "")
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(n=>n==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0 or g("corresponding_author")!="" and g("corresponding_author").replace("；",";").split(";").contains(a.name){super([#idx.join(",")#if g("corresponding_author").replace("；",";").split(";").contains(a.name){"*"}])}]}
  }).filter(ok).join(if en{[, ]}else{[，]})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15.8pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:612.28pt,height:824.88pt,margin:(x:64.94pt,top:77pt,bottom:66pt),numbering:none,header:none,footer:none)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.3pt,spacing:5.3pt,justify:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:60mm,stroke:.5pt),clearance:10pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:7.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let notes=if blind{()}else{
    let fields=(("received_date","收稿日期："),("revised_date","修订日期："),("funding","基金项目："),("first_author_bio","作者简介："),("corresponding_author_bio","通信作者："))
    fields.filter(v=>ok(g(v.first()))).map(v=>[#v.last()#g(v.first())])
  }
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:19.7pt,pitch:26.5pt,font:hei,weight:"bold",below:11.4pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{
    row(names(),fs:13.7pt,pitch:19pt,font:zh-kai,below:3pt)
    row(addresses(),fs:7.8pt,pitch:13.6pt,below:15.6pt)
  }
  block(width:100%,inset:(x:21pt,y:0pt),breakable:true,{
  if ok(sl("abstract")){
    row([#text(font:hei)[摘要：]#sl("abstract")],fs:8.83pt,pitch:14.55pt,font:cn,at:left)
  }
  if meta.keywords_list.len()>0{row([#text(font:hei)[关键词：]#meta.keywords_list.join("；")],fs:8.83pt,pitch:14.55pt,font:cn,at:left)}
  if ok(g("classification")) or ok(g("article_code")){row([#text(font:hei)[中图分类号：]#g("classification")#h(2em)文献标识码：A#if ok(g("article_code")){[#h(2em)文章编号：#g("article_code")]}],fs:8.83pt,pitch:14.55pt,at:left)}
  })
  if ok(g("title_en")){row(g("title_en"),fs:13.7pt,pitch:19.5pt,font:latin-serif,weight:"bold",above:15.6pt,below:9pt)}
  if authors.len()>0{
    row(names(en:true),fs:10.5pt,pitch:15.8pt,font:latin-serif,below:3pt)
    row(addresses(en:true),fs:7.8pt,pitch:13.6pt,font:latin-serif,below:15.6pt)
  }
  block(width:100%,inset:(x:21pt,y:0pt),breakable:true,{
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:8.83pt,pitch:14.55pt,font:cn,at:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:8.83pt,pitch:14.55pt,font:cn,at:left)}
  })
  v(15.6pt)
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:hei,size:10.3pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
  show heading:set block(sticky:true,above:5.1pt,below:5.1pt)
  show heading.where(level:1):set text(font:cn,size:13.7pt,weight:"regular")
  show heading.where(level:1):set block(above:9pt,below:8pt)
  show heading.where(level:3):set text(font:cn,size:10.3pt,weight:"regular")
  show heading.where(level:4):set text(font:cn,size:10.5pt)
  
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:hei,size:8.83pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:7.8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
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
      let token=("ceramic-bulletin-table",f.location())
      let headers=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:15.6pt,below:f.gap,{
        metadata(token)
        f.caption
        row(bilingual-tail(tail,n,[Table]),fs:8.83pt,pitch:14.6pt,font:latin-serif,weight:"bold")
      })
      set align(center)
      show block:set block(breakable:true)
      if headers!=none and headers.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let continuation=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,align:center,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){
            block(width:100%,above:0pt,below:0pt,{
              text(font:hei,size:8.83pt,weight:"bold")[表#n（续）]
              linebreak()
              text(font:latin-serif,size:8.83pt,weight:"bold")[Table #n, Continued]
              v(4pt)
            })
          }
        })
        table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
          table.header(continuation,table.hline(stroke:.75pt),..headers.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
      table-note(tail)
      v(15.6pt)
    }
  }
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      block(width:100%,above:15.6pt,below:15.6pt,breakable:false,align(center,{
        bits.first()
        table-note(tail)
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:8.83pt,pitch:14.6pt,font:latin-serif,weight:"bold")
      }))
    }
  }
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
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],at:left,above:8pt)}
  if slots.bib_entries.len()>0 or sl("bibliography") not in (none,[],[ ]){
    block(width:100%,sticky:true,above:15.6pt,below:5.1pt,align(center,text(font:hei,size:10.5pt)[参 考 文 献]))
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]) {render-bib(manual,size:7.8pt,leading:5.8pt,entry-spacing:5.8pt,hanging-indent:22pt)}
    if slots.bib_entries.len()>0{
      set text(font:cn,size:7.8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt)
      let translations=g("references_en").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let overrides=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      for e in slots.bib_entries{
        let own=translations.find(x=>x.first()==e.key)
        let full=overrides.find(x=>x.first()==e.key)
        let entry={
          if full!=none{text(full.last())}else{e.body}
          if e.lang=="zh" and own!=none{parbreak();own.last()}
        }
        [#block(width:100%,breakable:false,grid(columns:(25pt,1fr),align:left+top,if e.label==none and full!=none{[\[#e.index\]]}else{e.label},entry))#if e.target!=none{label(e.target)}]
      }
    }
  }
}
