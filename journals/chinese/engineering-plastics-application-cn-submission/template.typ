#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let s(k)=slots.at(k,default:[])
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
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:14.5pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let dual=g("layout")!="single"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22.5mm,y:23mm),columns:if dual{2}else{1},header:none,footer:none,numbering:none)
  set columns(gutter:20pt)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4pt,spacing:4pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:10pt,gap:4pt)
  show footnote.entry:set text(font:cn,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let front=block(width:100%,{
    row(meta.title,fs:18pt,pitch:26pt,font:hei,weight:"bold",below:14pt)
    if authors.len()>0{row(names(),fs:10.5pt,pitch:16pt,font:hei,below:2pt);row(addresses(),fs:8pt,pitch:13pt,below:10pt)}
    pad(x:14pt,{
      if ok(s("abstract")){row([#text(font:hei,weight:"bold")[摘要：]#s("abstract")],fs:9pt,pitch:15pt,font:zh-fangsong,at:left,indent:18pt)}
      if meta.keywords_list.len()>0{row([#text(font:hei,weight:"bold")[关键词：]#meta.keywords_list.join("；")],fs:9pt,pitch:15pt,font:zh-fangsong,at:left,indent:18pt)}
      if ok(g("classification")) or ok(g("document_code")){
        row([#if ok(g("classification")){[中图分类号：#g("classification")#h(1.2em)]}#if ok(g("document_code")){[文献标识码：#g("document_code")]}],fs:9pt,pitch:15pt,font:hei,weight:"bold",at:left,indent:18pt)
      }
    })
    if ok(g("title_en")){row(g("title_en"),fs:11pt,pitch:16pt,font:latin-serif,weight:"bold",above:12pt,below:5pt)}
    if authors.len()>0{row(names(en:true),fs:9pt,pitch:15pt,font:latin-serif);row(addresses(en:true),fs:8pt,pitch:13pt,font:latin-serif,below:3pt)}
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],fs:9pt,pitch:15pt,font:cn,at:left,indent:18pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:9pt,pitch:15pt,font:cn,at:left,indent:18pt)}
    v(5pt)
  })
  let notes=if not blind and (ok(g("funding")) or ok(g("corresponding_author")) or ok(g("correspondence"))){
    block(width:100%,{
      set text(font:cn,size:8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      line(length:49mm,stroke:.5pt);v(3pt)
      if ok(g("funding")){par([基金项目：#g("funding")])}
      if ok(g("corresponding_author")) or ok(g("correspondence")){par([通信作者：#g("corresponding_author")#if ok(g("corresponding_author")) and ok(g("correspondence")){[，]}#g("correspondence")])}
    })
  }else{[]}
  context{
    if dual{
      if measure(front,width:165mm).height+(if notes==[]{0pt}else{measure(notes,width:165mm).height})+20pt>251mm{
        set page(columns:1);front;if notes!=[]{notes}
      }else{
        place(top,scope:"parent",float:true,clearance:5pt,front)
        if notes!=[]{place(bottom,scope:"parent",float:true,clearance:14.5pt,notes)}
      }
    }else{front;if notes!=[]{place(bottom,scope:"column",float:true,clearance:14.5pt,notes)}}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:hei,weight:"bold",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(sticky:true,above:5pt,below:4pt)
  show heading.where(level:2):set text(font:zh-fangsong,weight:"regular",size:10.5pt)
  show heading.where(level:3):set text(font:cn,weight:"regular",size:10.5pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:cn,weight:"regular",size:10pt)
  // Editorial guide calls for decimal headings; the published introduction has no number.
  let body=s("body")
  let body-heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=body-heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (body-heads.len()==1 or body-heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading.where(level:1):h=>context {
    if intro and counter(heading).get().first()==1{[]}else{h}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:8.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:8.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:none,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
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
      let parts={
        block(width:100%,sticky:true,above:14.5pt,below:f.gap,{
          f.caption
          row(bilingual-tail(tail,n,[Table]),fs:8.5pt,pitch:13pt,font:latin-serif)
        })
        set align(center)
        show block:set block(breakable:true)
        t
        table-note(tail)
        v(14.5pt)
      }
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,block(breakable:false,parts))}else{parts}
    }
  }
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or bits.len() < 2{f}else{
      let n=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=bits.slice(1).join()
      let parts=block(width:100%,above:14.5pt,below:14.5pt,breakable:block.breakable,align(center,{
        bits.first()
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:8.5pt,pitch:13pt,font:latin-serif)
        table-note(tail)
      }))
      if f.placement!=none{place(top,scope:f.scope,float:true,clearance:4pt,parts)}else{parts}
    }
  }
  body
  if ok(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not blind and ok(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],at:left,above:8pt)}
  if slots.bib_entries.len()>0 or s("bibliography") not in (none,[],[ ]){
    row([参 考 文 献],font:hei,fs:10.5pt,pitch:15pt,weight:"bold",above:7pt,below:4pt)
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]) {render-bib(manual,size:8pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:18pt)}
    if slots.bib_entries.len()>0{
      set text(font:cn,size:8pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      let translations=g("references_en").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and ok(x.last()))
      let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
      for e in slots.bib_entries{
        let parts=e.body.fields().at("children",default:(e.body,))
        let prefix=if parts.len()>=3{plain(parts.slice(0,3).join())}else{""}
        let stripped=e.label==none and prefix=="["+str(e.index)+"]"
        let rest=if stripped{parts.slice(3)}else{parts}
        let main=rest.filter(x=>x.func()!=block).join()
        let counterpart=rest.find(x=>x.func()==block)
        let own=translations.find(x=>x.first()==e.key)
        let content={
          if e.lang=="en"{show regex("[,，] ?等\\."):t=>[, et al.];main}else{main}
          if own!=none{parbreak();own.last()}
          else if e.lang=="zh" and counterpart!=none and plain(counterpart.body).match(regex("^[A-Za-z][A-Za-z .'-]{2,}"))!=none{parbreak();counterpart.body}
        }
        let n=if stripped{[#sym.bracket.l#e.index#sym.bracket.r]}else{e.label}
        [#block(width:100%,breakable:false,{if n==none{set par(hanging-indent:18pt);content}else{grid(columns:(18pt,1fr),align:left+top,n,content)}})#if e.target!=none{label(e.target)}]
      }
    }
  }
}
