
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
  let row(c,fs:12pt,pitch:23.4pt,font:cn,weight:"regular",at:center,above:0pt,below:0pt,indent:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:79.38pt,top:77.7pt,bottom:60pt),numbering:none,header:none,footer:none)
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  set footnote.entry(separator:line(length:60mm,stroke:.5pt),clearance:10pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let notes=if blind{()}else{
    let fields=(("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("first_author_bio","作者简介："),("corresponding_author_bio","*通信作者（Author for correspondence. E-mail: "))
    fields.filter(v=>ok(g(v.first()))).map(v=>[#v.last()#g(v.first())#if v.first()=="corresponding_author_bio"{[）]}])
  }
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:16pt,pitch:27.4pt,font:cn,weight:"bold",below:4pt)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{
    row(names(),fs:12pt,pitch:23.4pt,font:cn,below:4pt)
    row(addresses(),fs:10.5pt,pitch:23.4pt,below:12pt)
  }
  if ok(sl("abstract")){
    row([#text(font:hei)[摘要：]#sl("abstract")],fs:12pt,pitch:23.4pt,font:cn,at:left)
  }
  if meta.keywords_list.len()>0{row([#text(font:hei)[关键词：]#meta.keywords_list.join("；")],fs:12pt,pitch:23.4pt,font:cn,at:left)}
  if ok(g("title_en")){row(g("title_en"),fs:14pt,pitch:27.4pt,font:latin-serif,above:12pt,below:4pt)}
  if authors.len()>0{
    row(names(en:true),fs:12pt,pitch:23.4pt,font:latin-serif,below:4pt)
    row(addresses(en:true),fs:10.5pt,pitch:19pt,font:latin-serif,below:12pt)
  }
  if ok(sl("abstract-en")){row([#strong[Abstract: ]#sl("abstract-en")],fs:12pt,pitch:23.4pt,font:cn,at:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:12pt,pitch:23.4pt,font:cn,at:left)}
  v(15.6pt)
  let body=sl("body")
  let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
  let first=heads.at(0,default:none)
  let intro=first!=none and first.depth==1 and first.body in ([引言],[前言],[绪论],[Introduction]) and (heads.len()==1 or heads.at(1).depth==1)
  set heading(numbering:if intro{(..ns)=>ns.pos().enumerate().map(((i,n))=>str(if i==0{n - 1}else{n})).join(".")}else{"1.1"})
  show heading:set text(font:cn,size:12pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:11.4pt,spacing:11.4pt,justify:false)
  show heading:set block(sticky:true,above:11.4pt,below:11.4pt)
  show heading.where(level:1):set text(font:cn,size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:11.4pt,below:11.4pt)
  show heading.where(level:3):set text(font:cn,size:12pt,weight:"bold")
  show heading.where(level:4):set text(font:cn,size:12pt)
  show heading.where(level:1):h=>context{if intro and h.numbering!=none and counter(heading).get().first()==1{[]}else{h}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:cn,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:11.4pt,spacing:11.4pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:cn,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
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
      let token=("plant-science-table",f.location())
      let headers=t.children.at(0,default:none)
      block(width:100%,sticky:true,above:15.6pt,below:f.gap,{
        metadata(token)
        f.caption
        row(bilingual-tail(tail,n,[Table]),fs:10.5pt,pitch:15.6pt,font:latin-serif,weight:"bold")
      })
      set align(center)
      show block:set block(breakable:true)
      if headers!=none and headers.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
        let continuation=table.cell(colspan:t.columns.len(),inset:0pt,stroke:none,align:center,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){
            block(width:100%,above:0pt,below:0pt,{
              text(font:hei,size:10.5pt,weight:"bold")[表#n（续）]
              linebreak()
              text(font:latin-serif,size:10.5pt,weight:"bold")[Table #n, Continued]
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
      block(width:100%,above:15.6pt,below:15.6pt,align(center,{
        bits.first()
        table-note(tail)
        v(f.gap)
        f.caption
        row(bilingual-tail(tail,n,[Fig.]),fs:10.5pt,pitch:15.6pt,font:latin-serif,weight:"bold")
      }))
    }
  }
  body
  if ok(g("data_statement")){row([#strong[数据共享：]#g("data_statement")],at:left)}
  if ok(sl("appendix")){
    let appendix-content = sl("appendix")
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
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],at:left,above:8pt)}
  if slots.bib_entries.len()>0 or sl("bibliography") not in (none,[],[ ]){
    block(width:100%,sticky:true,above:15.6pt,below:5.1pt,align(left,text(font:cn,size:12pt,weight:"bold")[参考文献：]))
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]) {render-bib(manual,size:10.5pt,leading:8pt,entry-spacing:8pt,hanging-indent:22pt)}
    if slots.bib_entries.len()>0{
      set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
      let styled(value)={
        let bits=value.split("*")
        if calc.rem(bits.len(),2)==0{text(value)}else{
          bits.enumerate().map(((i,x))=>text(x,style:if calc.rem(i,2)==0{"normal"}else{"italic"})).join()
        }
      }
      let items=slots.bib_entries.map(e=>{
        let override=overrides.find(x=>x.first()==e.key)
        if override!=none{
          e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#styled(override.last())]}else{styled(override.last())})
        }
        e
      })
      for e in items{
        [#block(width:100%,breakable:false,above:0pt,below:8pt,if e.label==none{set par(hanging-indent:22pt);e.body}else{grid(columns:(22pt,1fr),align:left+top,e.label,e.body)})#if e.target!=none{label(e.target)}]
      }

    }
  }
  if ok(sl("plate-notes")){row([#strong[图 版 说 明]],above:15.6pt);row(sl("plate-notes"),fs:10.5pt,pitch:19pt,at:left)}
  if ok(sl("plate-notes-en")){row([#strong[Explanation of Plates]],above:15.6pt);row(sl("plate-notes-en"),fs:10.5pt,pitch:19pt,at:left)}
  if ok(sl("plates")){
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"I",supplement:[图版])
    show figure.where(kind:image):f=>context{
      let n=numbering("I",..f.caption.counter.at(f.location()))
      let a=authors.at(0,default:none)
      let cn-name=if a!=none{a.name+if authors.len()>1{"等："}else{"："}}else{""}
      let en-name=if a!=none and ok(a.at("name_en",default:"")){a.name_en+if authors.len()>1{" et al.: "}else{": "}}else{""}
      pagebreak(weak:true)
      block(width:100%,sticky:true,below:4pt,{
        set text(font:cn,size:10.5pt)
        grid(columns:(1fr,1fr),align:left,[#cn-name 图版#n],align(right,[#en-name Plate #n]))
      })
      align(center,f.body)
      if f.caption!=none {row(f.caption.body,fs:10.5pt,pitch:19pt,at:left,above:4pt)}
    }
    sl("plates")
  }
}
