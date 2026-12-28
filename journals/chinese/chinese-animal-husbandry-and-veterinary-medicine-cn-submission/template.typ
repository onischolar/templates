#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  let pitch=13pt
  let gap=pitch - point
  let tiny=9pt
  let caption-size=9pt
  let simple(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(simple).join("")}else if x==[ ]{" "}else if x in (parbreak(),linebreak()){ "\n" }else{""}
  let run(x,size,font:zh-serif,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
  let center-line(x,size,font:zh-serif,weight:"regular",after:gap)=if has(x){
    block(width:100%,sticky:true,below:after,align(center,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      run(x,size,font:font,weight:weight)
    }))
  }
  let field(k,x,font:zh-serif,sticky:false)=if has(x){
    block(below:gap,sticky:sticky,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
      run([#k#x],tiny,font:font)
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
      center-line(marked.join(", "),if en{point}else{point},font:if en{latin-serif}else{zh-serif})
      let units=visible.map(k=>[
        #if keys.len()>1{super(index(k))}#if en{{show regex("[A-Za-z]+"): txt => emph(txt); translated(k)}}else{k}
      ])
      if units.len()>0{center-line([(#units.join(if en{"; "}else{"；"}))],tiny,font:if en{latin-serif}else{zh-serif})}
    }
  }
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none)
  set text(font:zh-serif+latin-serif,lang:"zh",size:point,top-edge:point,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let heading-parts=(slots.at("body",default:[]),slots.at("appendix",default:[])).filter(x=>x!=none).map(x=>if x.has("children"){x.children}else{(x,)}).flatten()
  let first-heading=heading-parts.find(x=>x.func()==heading and x.depth==1)
  let intro=first-heading!=none and first-heading.body in ([引言],[前言],[绪论])
  let count-head(..nums)={
    let ns=nums.pos()
    if not (intro and ns.first()==1){numbering("1.1",ns.first() - if intro{1}else{0},..ns.slice(1))}
  }
  set heading(numbering:count-head)
  show heading:it=>context{
    let first=query(heading.where(level:1)).at(0,default:none)
    if not (first!=none and it.location()==first.location() and it.body in ([引言],[前言],[绪论])){
      block(width:100%,sticky:true,above:gap,below:gap,{
        set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
        let ns=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
        let parts=simple(it.body).split(" || ")
        run([#ns#if ns!=[]{h(.65em)}#if it.level==3 and parts.len()==2{parts.first()}else{it.body}],if it.level==1{12pt}else{point},font:if it.level==3{zh-serif}else{zh-sans},weight:if it.level==3{"regular"}else{"bold"})
        if it.level==3 and parts.len()==2{h(4em);run(parts.last(),point)}
      })
    }
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set text(size:tiny/.85)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let native-extra=block.where(above:.35em)
  let caption-run(x,table:false,font:zh-sans)=block(width:100%,sticky:table,above:4pt,align(if table{left}else{center},{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    run(x,caption-size,font:font,weight:"bold")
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
      show native-extra:e=>if e.body.func()!=align{caption-run([Fig. #n #e.body],font:latin-serif)}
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
    let first=it.location().page()
    show table:t=>table-style(t,continued:table.cell(colspan:t.columns.len(),inset:0pt,align:center,context{
      if here().page()!=first{run([表#n（续）],caption-size,font:zh-sans,weight:"bold")}
    }))
    if extras!=none and extras.func()==(context {}).func() and it.caption!=none{
      show native-extra:e=>if e.body.func()==align{e}
      show figure.caption.where(position:top):cap=>{
        cap
        show native-extra:e=>if e.body.func()!=align{caption-run([Table #n #e.body],table:true,font:latin-serif)}
        extras
      }
      if measure(it,width:172mm).height < 123.5mm{block(breakable:false,it)}else{it}
    }else{it}
  }
  show figure.caption:cap=>context{
    let k=if cap.kind==table{[表]}else{[图]}
    let n=cap.counter.display(cap.numbering)
    caption-run([#k#n#h(.65em)#cap.body],table:cap.kind==table)
  }
  set table(stroke:none,inset:(x:3pt,y:2.5pt),align:(x,_)=>if x==0{left}else{center})
  show table:set text(font:zh-serif,size:tiny,top-edge:tiny,bottom-edge:0pt)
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
  center-line([#meta.title#if notes.any(has){
    let labels=("基金项目：","第一作者：","通信作者：")
    let lines=notes.enumerate().filter(((_,v))=>has(v)).map(((i,v))=>[#text(font:zh-sans,labels.at(i))#v])
    footnote(numbering:_=>[],lines.join(linebreak()))
    counter(footnote).update(0)
  }],18pt,weight:"bold")
  profiles()
  field([#text(font:zh-sans)[摘要：]],part("abstract"))
  field([#text(font:zh-sans)[关键词：]],meta.at("keywords_list",default:()).join("；"))
  if has(val("title_en")) or has(part("abstract-en")) or has(meta.at("keywords_en",default:none)){
    center-line(val("title_en"),16pt,font:latin-serif,weight:"bold")
    profiles(en:true)
    field([*Abstract:* ],part("abstract-en"),font:latin-serif)
    field([*Key words:* ],meta.at("keywords_en_list",default:()).join("；"),font:latin-serif)
  }
  part("body")
  if named and has(part("acknowledgements")){
    block(sticky:true,below:gap,run([致谢],caption-size,font:zh-sans,weight:"bold"))
    part("acknowledgements")
  }
  if has(part("appendix")){{
      let ap-content=part("appendix")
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
  if has(part("bibliography")){
    block(sticky:true,above:gap,below:4pt,run([参考文献],caption-size,font:zh-sans,weight:"bold"))
    set text(font:zh-serif,size:tiny,top-edge:tiny,bottom-edge:0pt)
    let rows=slots.at("bib_entries",default:())
    let english=if has(part("bibliography-en")){simple(part("bibliography-en")).split("\n")}else{()}
    if rows.len()>0{
      slots.at("bib_manual", default: none)
      set par(first-line-indent:0pt,hanging-indent:13pt,leading:4pt,spacing:4pt,justify:false)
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
            if not roman.ends-with("(in Chinese)") {[ (in Chinese)]}
          }
        ])
        if e.target==none{entry}else{[#entry#label(e.target)]}
      }
    }else{render-bib(part("bibliography"),size:tiny,leading:4pt,entry-spacing:4pt)}
  }
}
