#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let cn=(..zh-serif,..latin-serif).dedup()
  let en=latin-serif
  let black=zh-sans
  let kai=(..zh-kai,..latin-serif).dedup()
  let point=10.5pt
  let line=15.75pt
  let gap=line - point
  let note=9pt
  let foot=7.5pt
  let fang=(..zh-fangsong,..latin-serif).dedup()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let valid(x)=x!=none and x!="" and x!=[]
  let blind=meta.at("is_blind",default:false)
  let people=if blind {()}else{meta.at("authors",default:())}
  let person(a,key)=a.at(key,default:"")
  let units(a)=a.at("affiliation_list",default:()).filter(u=>valid(u.name))
  let pool=people.map(units).flatten()
  let rows(v)=v.split("\n").map(x=>x.split("|"))
  let spec=rows(g("unit_groups")).filter(x=>x.len()==5 and valid(x.at(1)))
  let group(u)={
    let row=spec.find(x=>x.first()==u.name)
    if row==none {u.name}else{row.at(1)}
  }
  let keys=pool.map(group).dedup()
  let members(k)=pool.filter(u=>group(u)==k).map(u=>u.name).dedup()
  let num(k)=if keys.len()>1 {str(keys.position(n=>n==k)+1)}else{""}
  let suffix(k,name)=if members(k).len()>1 {numbering("a",members(k).position(n=>n==name)+1)}else{""}
  let title=g("title")
  let cls(k)=k.replace(regex("[\s　]"),"")
  set document(title:title,author:people.map(a=>person(a,"name")).filter(valid))
  set page(paper:"a4",margin:(top:26.8mm,bottom:18mm,x:20mm),header:none,
    footer-descent:0pt,footer:context {
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},text(font:cn,size:10.5pt,[·#(n)·]))
    })
  set text(font:cn,lang:"zh",size:point,top-edge:point,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote.entry:set text(font:cn,size:foot,top-edge:foot,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let unit-row(eng)={
    let shown=keys.map(k=>{
      let names=members(k)
      let branch=spec.filter(x=>x.at(1)==k and x.first() in names)
      let kname=if eng {branch.map(x=>x.at(3)).find(valid)}else{k}
      let value=if branch.len()>0 {
        let detail=names.map(n=>{
          let row=branch.find(x=>x.first()==n)
          let label=if row==none {none}else{row.at(if eng {4}else{2})}
          if valid(label) {[(#suffix(k,n)) #label]}else{[]}
        }).filter(valid).join(if eng {[, ]}else{[、]})
        if valid(kname) {if valid(detail) {[#kname #detail]}else{[#kname]}}else{[]}
      }else if eng {
        let name=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(valid)
        if valid(name) {[#name]}else{[]}
      }else{[#k]}
      if valid(value) {if keys.len()>1 {[#num(k). #value]}else{value}}else{[]}
    }).filter(valid)
    if shown.len()>0 {if eng {[(#shown.join([; ]))]}else{[（#shown.join([；])）]}}else{[]}
  }
  let people-row(eng)={
    let key=if eng {"name_en"}else{"name"}
    people.filter(a=>valid(person(a,key))).map(a=>{
      let marks=units(a).map(u=>num(group(u))+suffix(group(u),u.name)).filter(valid).dedup()
      [#person(a,key)#if marks.len()>0 {super(marks.join(","))}]
    }).join(if eng {[, ]}else{[，]})
  }
  let center-line(x,size,font,weight:"regular",below:gap)=if valid(x) {
    block(width:100%,sticky:true,below:below,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x))
    })
  }
  let field(label,contents,font,lang)=if valid(contents) {
    block(width:100%,below:gap,{
      set text(font:font,size:point,top-edge:point,bottom-edge:0pt,lang:lang)
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
      text(font:if lang=="zh" {black}else{font},weight:"bold",label)
      contents
    })
  }
  let dates=(( [收稿日期：],g("received") ),( [修回日期：],g("revised") ))
    .filter(x=>valid(x.last())).map(x=>[#x.first()#x.last()]).join([；])
  let support=if valid(g("funding")) {text(font:kai,[基金项目：#g("funding")])}else{[]}
  let contact=if valid(g("corresponding")) or valid(g("corresponding_email")) {
    [#if valid(g("corresponding")) {text(font:kai,[通信作者：#g("corresponding")])}
    #if valid(g("corresponding_email")) {[ Email: #link("mailto:"+g("corresponding_email"),g("corresponding_email"))]}]
  }else{[]}
  let supplement=g("document_type")=="supplement"
  let idnotes=if blind {()}else{(dates,support,contact).filter(valid)}
  if supplement {
    center-line([论文附加说明],16pt,cn,weight:"bold",below:gap)
    center-line(title,14pt,cn,weight:"bold",below:gap)
  }else{
  if not blind and valid(g("doi")) {
    v(8pt)
    block(above:0pt,below:6pt,[#set par(first-line-indent:0pt);#strong([DOI:]) #g("doi")])
  }
  if valid(title) {
    center-line([#title#if idnotes.len()>0 {
      footnote(numbering:(_)=>text("*"),idnotes.join(linebreak()))
    }],22pt,cn,weight:"bold",below:5pt)
  }
  center-line(people-row(false),14pt,fang)
  center-line(unit-row(false),note,cn,below:7.8pt)
  field([摘 要：],s("abstract"),kai,"zh")
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {field([关键词：],kw.join("："),kai,"zh")}
  if not blind and valid(g("osid")) {
    field([开放科学（资源服务）标识码（OSID）： ],g("osid"),cn,"zh")
  }
  if valid(g("clc")) or valid(g("document_code")) {
    block(width:100%,above:gap,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      let cl=if valid(g("clc")) {[#text(font:black,weight:"bold",[中图分类号：])#g("clc")]}else{[]}
      let typ=if valid(g("document_code")) {[#text(font:black,weight:"bold",[文献标志码：])#g("document_code")]}else{[]}
      grid(columns:(48%,52%),cl,typ)
    })
  }
  center-line(g("title_en"),16pt,en,weight:"bold")
  center-line(people-row(true),12pt,en)
  center-line(unit-row(true),note,en)
  field([Abstract: ],s("abstract-en"),en,"en")
  let kwe=meta.at("keywords_en_list",default:())
  if kwe.len()>0 {field([Key Words: ],kwe.join("; "),en,"en")}
  }
  set heading(numbering:(..ns)=>ns.pos().map(str).join("."))
  show heading:it=>context {
    let nums=counter(heading).at(it.location())
    let is-intro=it.level==1 and it.body.has("text") and cls(it.body.text)=="引言"
    if is-intro and it.numbering!=none {counter(heading).update(nums.slice(0,1).map(n=>n - 1))}
    let number=if it.numbering==none {[]}else if is-intro {[0]}else{numbering(it.numbering,..nums)}
    let size=if it.level==1 {12pt}else{point}
    block(width:100%,sticky:true,above:gap,below:gap,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      text(font:black,size:size,top-edge:point,bottom-edge:0pt,
        weight:"bold",[#number#if number!=[]{h(.5em)}#it.body])
    })
  }
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):it=>context {
    let step=text.size + par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:note,top-edge:note)
  let e-titles=rows(g("table_captions_en")).filter(x=>x.len()==2).fold((:),(data,x)=>{
    data.insert(x.first(),x.last());data
  })
  show figure.caption:cap=>context {
    let i=cap.counter.get().first()
    let tab=cap.kind==table
    block(width:100%,sticky:tab,align(center,{
      text(font:black,size:note,top-edge:note,weight:"bold",
        [#cap.supplement#if cap.numbering!=none {h(.24em); text(str(i))}#h(.6em)#cap.body])
      if tab and valid(e-titles.at(str(i),default:"")) {
        linebreak()
        text(font:en,size:note,top-edge:note,[Tab.#i #e-titles.at(str(i))])
      }
    }))
  }
  show figure.caption:set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:false)
  set table(stroke:none,inset:(x:5pt,y:3pt))
  show table:t=>{
    let head=t.children.first(default:none)
    if head!=none and head.func()==table.header and not t.children.any(c=>c.func() in (table.hline,table.vline)) {
      let args=t.fields()
      let children=args.remove("children")
      table(..args,table.header(table.hline(stroke:.75pt),..head.children,
        table.hline(stroke:.42pt),repeat:head.at("repeat",default:true)),
        ..children.slice(1),table.hline(stroke:.75pt))
    } else {t}
  }
  show table:set text(font:cn,size:note,top-edge:note)
  show table:set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:false)
  counter(footnote).update(0)
  if supplement{
    if valid(s("appendix")){s("appendix")}else{s("body")}
  }else{
    s("body")
    if valid(s("appendix")){block(above:7.8pt,below:7.8pt,[附录未排入正文稿。请在「导出文件」中选择「独立附加说明（附录）」另存。])}
  }
  if not blind and not supplement and valid(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(sticky:true,above:7.8pt,below:gap,text(font:black,size:point,weight:"bold",[参考文献：]))
    set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:false)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:line - note,spacing:line - note); slots.at("bib_manual",default:none)}
    if refs.len()>0 {oni-bib-default(mode:"hanging",entries:refs,leading:line - note,entry-spacing:line - note)}
  }
  if not blind and not supplement {
    let notes=rows(g("author_bios")).filter(x=>x.len()==2)
    let bios=people.map(a=>{
      let n=person(a,"name")
      let bi=notes.find(x=>x.first()==n)
      if bi!=none and valid(bi.last()) {[#text(font:black,weight:"bold",n) #bi.last()]}else{[]}
    }).filter(valid)
    if bios.len()>0 {
      block(sticky:true,above:8pt,below:gap,text(font:black,size:point,weight:"bold",[作者简介：]))
      set text(font:cn,size:note,top-edge:note)
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      bios.join(parbreak())
    }
  }

}
