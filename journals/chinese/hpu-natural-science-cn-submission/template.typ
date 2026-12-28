#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
  let val(k)=meta.at(k,default:none)
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],())
  let named=not val("is_blind")
  let people=if named{meta.at("authors",default:())}else{()}
  let pool=people.map(p=>p.affiliation_list).flatten().filter(u=>has(u.name))
  let keys=pool.map(u=>u.name).dedup()
  let index(k)=str(keys.position(x=>x==k)+1)
  let translated(k)=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(has)
  let point=10.5pt
  let pitch=15.6pt
  let gap=pitch - point
  let tiny=7.5pt
  let abstract-pitch=15.6pt
  let caption-size=9pt
  let simple(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(simple).join("")}else if x==[ ]{" "}else if x in (parbreak(),linebreak()){ "\n" }else{""}
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:gap)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif,sticky:false,indent:0pt,size:point,after:5.1pt)=if has(x){
    block(width:100%,inset:(x:indent),below:after,sticky:sticky,{
      set par(first-line-indent:0pt,leading:abstract-pitch - size,spacing:abstract-pitch - size,justify:true)
      run([#k#x],size,font:font)
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
    let marked=people.filter(p=>has(p.at(key,default:none))).map(p=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in visible).dedup()
      [#p.at(key)#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),if en{point}else{12pt},font:if en{latin-serif}else{zh-kai})
      let units=visible.map(k=>[
        #if keys.len()>1{index(k)+". "}#if en{
          let a=translated(k)
          for tok in a.matches(regex("[0-9]+|[^0-9]+")){
            if tok.text.match(regex("^[0-9]+$"))!=none{tok.text}else{
              for unit in tok.text.matches(regex("[[:alpha:]]+|[^[:alpha:]]+")){
                if unit.text.match(regex("^[[:alpha:]]+$"))!=none{emph(unit.text)}else{unit.text}
              }
            }
          }
        }else{k}
      ])
      if units.len()>0{context{
        let v=[（#units.join(if en{"; "}else{"；"})）]
        let ff=if en{latin-serif}else{zh-serif}
        if measure(run(v,tiny,font:ff)).width > 170mm{
          block(width:100%,below:6pt,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true);run(v,tiny,font:ff)})
        }else{center-line(v,tiny,font:ff,after:6pt)}
      }}
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:56.7pt,top:51.05pt,bottom:52.4pt),header:none,footer:none)
  set text(font:zh-serif+latin-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let count-head(..nums)={
    let ns=nums.pos()
    numbering("1.1",ns.first()-1,..ns.slice(1))
  }
  set heading(numbering:count-head)
  show heading:it=>context{
    block(width:100%,inset:(left:if it.level==3{36.75pt}else{0pt}),sticky:true,above:8pt,below:8pt,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
      run([#ns#if ns!=[]{h(1em)}#it.body],if it.level==1{14pt}else{point},font:if it.level==3{zh-kai}else{zh-sans},weight:if it.level<=2{"bold"}else{"regular"})
    })
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:tiny/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let native-extra=block.where(above:.35em)
  let caption-run(x,table:false,font:zh-serif)=block(width:100%,sticky:table,above:4pt,align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    run(x,caption-size,font:font)
  }))
  show figure.where(kind:image):it=>context{
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    let n=it.counter.display(it.numbering)
    show figure.caption.where(position:bottom):cap=>{
      if extras!=none and extras.func()==(context {}).func(){
        set figure.caption(position:top)
        show native-extra:e=>if e.body.func()==align{e}
        extras
      }
      show native-extra:e=>if e.body.func()!=align{caption-run([Fig.#n #e.body],font:latin-serif)}
      cap
    }
    if it.placement==none{block(above:pitch,below:pitch,it)}
    else{set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));it}
  }
  let table-style(t,continued:none)={
    let top=t.children.at(0,default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline,table.footer)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(..if continued==none{()}else{(continued,)},table.hline(stroke:.8pt),..top.children,
        table.hline(stroke:.45pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):it=>context{
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    let n=it.counter.display(it.numbering)
    let idx=query(figure.where(kind:table)).position(g=>g.location()==it.location())
    let mark=label("oni-table-first-"+str(if idx==none{0}else{idx}))
    show figure.caption:cap=>[#metadata(none)#mark#cap]
    show table:t=>table-style(t,continued:table.cell(colspan:t.columns.len(),inset:0pt,align:center,context{
      let a=query(mark).at(0,default:none)
      let first=if a==none{it.location().page()}else{a.location().page()}
      if here().page()!=first{block(width:100%,inset:(bottom:5pt),run([表#n（续）],caption-size,font:zh-sans,weight:"bold"))}
    }))
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:top):cap=>{
        cap
        show native-extra:e=>if e.body.func()!=align{caption-run([Tab.#n #e.body],table:true,font:latin-serif)}
        extras
      }
      if it.placement!=none{it}else if measure(it,width:170mm).height < 112mm{block(breakable:false,it)}else{block(width:100%,breakable:true,{block(sticky:true,above:0pt,below:it.gap,it.caption);
show block:set block(breakable:true);it.body})}
    }else if it.placement==none{block(width:100%,breakable:true,{if it.caption!=none{block(sticky:true,above:0pt,below:it.gap,it.caption)};show block:set block(breakable:true);it.body})}else{it}
  }
  show figure.caption:cap=>context{
    let k=if cap.kind==table{[表]}else{[图]}
    let n=cap.counter.display(cap.numbering)
    caption-run([#k#n#h(.45em)#cap.body],table:cap.kind==table)
  }
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:(x,_)=>if x==0{left}else{center})
  show table:set text(font:zh-serif+latin-serif,size:tiny,top-edge:tiny,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:line(length:30%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.3pt,spacing:3.3pt,justify:false)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let notes=if named{
    (val("funding"),val("first_author_bio"),val("corresponding_author_bio"))
  }else{()}
  let notes-front()=if notes.any(has){
    let labels=("基金项目：","第一作者简介：","通讯作者简介：")
    let lines=notes.enumerate().filter(((_,v))=>has(v)).map(((i,v))=>[#text(font:zh-sans,labels.at(i))#v])
    block(above:0pt,below:0pt,footnote(numbering:_=>[],lines.join(linebreak())))
    counter(footnote).update(0)
  }
  let front=block(width:100%,{
    center-line(meta.title,22pt,font:zh-serif,weight:"bold",after:12pt)
    if has(val("title_zh_sub")){center-line([—#val("title_zh_sub")],14pt,font:zh-fangsong)}
    profiles()
    field([#text(font:zh-sans,weight:"bold")[摘 要：]],part("abstract"),font:zh-kai,indent:21pt)
    field([#text(font:zh-sans,weight:"bold")[关键词：]],meta.at("keywords_list",default:()).join("；"),font:zh-kai,indent:21pt)
    if has(val("clc")){field([], [中图分类号：#val("clc")],font:zh-sans)}
    if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
      center-line(val("title_en"),14pt,font:latin-serif,weight:"bold",after:7pt)
      profiles(en:true)
      field([#text(font:zh-sans,weight:"bold")[Abstract: ]],part("abstract-en"),font:latin-serif)
      field([#text(font:zh-sans,weight:"bold")[Key words: ]],meta.at("keywords_en_list",default:()).join("; "),font:latin-serif)
    }
  })
  let article()={
  part("body")
  if named and has(part("acknowledgements")){
    block(sticky:true,below:gap,run([致谢],caption-size,font:zh-sans,weight:"bold"))
    part("acknowledgements")
  }
  if has(part("appendix")){render-appendix(part("appendix"))}
  if has(part("bibliography")) or has(part("bibliography-en")){
    block(sticky:true,above:gap,below:4pt,run([参考文献],10.5pt,font:zh-sans,weight:"bold"))
    set text(font:zh-serif+latin-serif,size:caption-size,top-edge:caption-size,bottom-edge:0pt)
    let rows=slots.at("bib_entries",default:())
    let english=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n")}else{()}
    if rows.len()>0{
      set par(first-line-indent:0pt,hanging-indent:13pt,leading:4pt,spacing:4pt,justify:false)
      slots.at("bib_manual", default: none)
      for (i,e) in rows.enumerate(){
        let key=e.key+" = "
        let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
        let translated=if e.lang=="zh" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}else{none}
        let entry=block(below:4pt,sticky:i==rows.len()-2,[
          #if e.label!=none{e.label;[ ]}
          #e.body
          #if translated!=none{
            let roman=translated.slice(separator.len())
            linebreak(); roman
          }
        ])
        if e.target==none{entry}else{[#entry#label(e.target)]}
      }
    }else{render-bib(part("bibliography"),size:caption-size,leading:4pt,entry-spacing:4pt)}
    let matched=rows.map(e=>{
      let key=e.key+" = "
      let separator=if english.any(v=>v.starts-with(key)){key}else{" "+key}
      if e.lang=="zh" and e.key!=""{english.find(v=>v.starts-with(separator) and v.len()>separator.len())}
    })
    let unmatched=english.filter(v=>v not in (""," ") and v not in matched)
    if unmatched.len()>0{
      block(above:4pt, [未匹配的英文译文（请核对引文键）：#unmatched.map(v=>text(v)).join(linebreak())])
    }
  }
  }
  notes-front()
  front
  article()
}
