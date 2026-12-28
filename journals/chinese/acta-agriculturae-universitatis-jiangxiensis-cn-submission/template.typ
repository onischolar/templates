#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}

#let oni-template(meta:(:),slots:(:)) = {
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
  let pitch=19.5pt
  let gap=pitch - point
  let small=9pt
  let simple(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(simple).join("")}else if x==[ ]{" "}else if x==parbreak() or x==linebreak(){"\n"}else{""}
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:gap)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif)=if has(x){
    block(below:gap,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
      if font==latin-serif{
        show regex("\\[(Objective|Method|Result|Conclusion)\\]"):strong
        run([#strong(k)#x],point,font:font)
      }else{
        show regex("【(目的|方法|结果|结论)】"):strong
        run([#strong(k)#x],point,font:font)
      }
    })
  }
  let profiles(en:false)={
    let key=if en{"name_en"}else{"name"}
    let visible=if en{keys.filter(k=>has(translated(k)))}else{keys}
    let marked=people.enumerate().filter(((_,p))=>has(p.at(key,default:none))).map(((i,p))=>{
      let ids=p.affiliation_list.map(u=>u.name).filter(k=>k in visible).dedup()
      [#p.at(key)#if keys.len()>1 and ids.len()>0{super(ids.map(index).join(","))}#if val("corresponding_index")==i+1{super([\*])}]
    })
    if marked.len()>0{
      center-line(marked.join(if en{", "}else{"，"}),point,font:if en{latin-serif}else{zh-fangsong},weight:"bold",after:9pt)
      let units=visible.map(k=>[#if visible.len()>1{index(k)+". "}#if en{translated(k)}else{k}])
      if units.len()>0{
        if en{
          block(width:100%,sticky:true,below:gap,{
            set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
            run([(#units.join("; "))],point,font:latin-serif)
          })
        }else{center-line([（#units.join("；")）],point)}
      }
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:20mm,header:none,footer-descent:7pt,footer:context align(center,run(counter(page).display("1"),small,font:latin-serif)))
  set text(font:zh-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2.5em,all:true),leading:gap,spacing:gap,justify:true)
  show regex("【(研究意义|前人研究进展|本研究切入点|拟解决的关键问题)】"):strong
  let heading-parts=(slots.at("body",default:[]),slots.at("appendix",default:[])).filter(x=>x!=none).map(x=>if x.has("children"){x.children}else{(x,)}).flatten()
  let first-heading=heading-parts.find(x=>x.func()==heading and x.depth==1)
  let intro=first-heading!=none and first-heading.body in ([前言],[引言])
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    if not (intro and ns.first()==1){numbering("1.1",ns.first() - if intro{1}else{0},..ns.slice(1))}
  })
  show heading:it=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if not (first!=none and it.location()==first.location() and it.body in ([前言],[引言])){
      block(width:100%,sticky:true,above:gap,below:gap,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
        let parts=simple(it.body).split(" || ")
        run([#ns#if ns!=[]{h(.65em)}#if parts.len()==2{parts.first()}else{it.body}],
         if it.level==1{14pt}else{point},font:if it.level>=3{zh-kai}else{zh-sans},weight:if it.level>=3{"regular"}else{"bold"})
        if parts.len()==2{h(1em);run(parts.last(),point)}
      })
    }
  }
  show figure:set text(size:small/.85)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let native-extra=block.where(above:.35em)
  let caption-run(x,table:false,font:zh-serif)=block(width:100%,sticky:table,above:4pt,align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    run(x,small,font:font,weight:if table{"bold"}else{"regular"})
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
  show figure.where(kind:table):it=>context{
    set block(breakable:true)
    let extras=if it.body.has("children"){it.body.children.last()}else{none}
    let n=it.counter.display(it.numbering)
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:top):cap=>{
        cap
        show native-extra:e=>if e.body.func()!=align{caption-run([Tab.#n #e.body],table:true,font:latin-serif)}
        extras
      }
      if measure(it,width:170mm).height < 128mm{block(breakable:false,it)}else{it}
    }else{it}
  }
  show figure.caption:cap=>context{
    let k=if cap.kind==table{[表]}else{[图]}
    let n=cap.counter.display(cap.numbering)
    caption-run([#k#n#h(.65em)#cap.body],table:cap.kind==table)
  }
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:center)
  show table:t=>{
    let top=t.children.first(default:none)
    if top!=none and top.func()==table.header and not t.children.any(x=>x.func() in (table.vline,table.hline)){
      let opts=t.fields()
      let cs=opts.remove("children")
      table(..opts,table.header(table.hline(stroke:.8pt),..top.children,
        table.hline(stroke:.45pt),repeat:top.at("repeat",default:true)),..cs.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show table:set text(font:zh-serif,size:small,top-edge:small,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:line(length:31%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:small,top-edge:small,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  let fn=if named{
    (([基金项目：],val("funding")),([],val("funding_en")),([作者简介：],val("first_author_note")),
      ([\*通信作者：],val("corresponding_author_note"))).filter(((_,v))=>has(v))
  }else{()}
  center-line([#meta.title#if fn.len()>0{
    footnote(numbering:_=>[],fn.map(((k,v))=>[#k#v]).join(linebreak()))
    counter(footnote).update(0)
  }],22pt,font:zh-sans,weight:"bold",after:13pt)
  profiles()
  field([摘要：],part("abstract"))
  field([关键词：],meta.at("keywords_list",default:()).join("；"))
  if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
    center-line(val("title_en"),16pt,font:latin-serif,weight:"bold",after:13pt)
    profiles(en:true)
    field([Abstract: ],part("abstract-en"),font:latin-serif)
    field([Keywords: ],meta.at("keywords_en_list",default:()).join("；"),font:latin-serif)
  }
  let ids=(( [中图分类号:],val("clc") ),( [文献标志码:],val("document_code") )).filter(((_,v))=>has(v))
  if ids.len()>0{
    block(below:gap,{set par(first-line-indent:0pt);run(ids.map(((k,v))=>[#k#v]).join(h(1em)),small)})
  }
  part("body")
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
  if has(part("appendix")){render-appendix(part("appendix"))}
  if named and has(part("acknowledgements")){
    block(sticky:true,below:gap, inset:(left:2em),run([致谢],point,font:zh-sans,weight:"bold"))
    part("acknowledgements")
  }
  let translations=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n").filter(x=>x!="")}else{()}
  let keyed=translations.map(t=>t.match(regex("^\\s*([^\\s]+) = (.+)$")))
  let raw-refs=slots.at("bib_entries",default:())
  let match-index(e)=if e.lang=="zh" and e.key!=""{keyed.position(x=>x!=none and x.captures.at(0)==e.key)}else{none}
  let used=raw-refs.map(match-index).filter(x=>x!=none)
  let refs=raw-refs.map(e=>{
    let index=match-index(e)
    if index==none{e}else{(..e,body:[#e.body#linebreak()#keyed.at(index).captures.at(1)])}
  })
  let unmatched=translations.enumerate().filter(((i,t))=>i not in used).map(((i,t))=>t)
  if refs.len()>0 or has(part("bibliography")) or unmatched.len()>0{
    block(sticky:true,above:gap,below:gap,run([参考文献：],point,font:zh-sans,weight:"bold"))
    set text(font:zh-serif,size:small,top-edge:small,bottom-edge:0pt)
    manual-and-structured-bib(slots,mode:"hanging",entries:refs,hanging-indent:16pt,leading:4pt,entry-spacing:4pt)
    if unmatched.len()>0{
      block(sticky:true,above:gap,[未关联英文译文（请按「引用键 = 英文译文」填写，使译文与中文条目对应）：])
      for t in unmatched{t;parbreak()}
    }
  }
  if named and has(val("author_archive")){
    block(sticky:true,above:gap,below:gap,inset:(left:2em),run([文章末页作者信息（编辑部存档使用）：],point,weight:"bold"))
    par(run([作者简介：#val("author_archive")],point))
  }
}
