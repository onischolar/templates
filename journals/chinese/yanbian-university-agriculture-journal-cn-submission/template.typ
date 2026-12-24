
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
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let valid(x)=x!=none and x!="" and x!=[]
  let blind=meta.at("is_blind",default:false)
  let people=if blind {()}else{meta.at("authors",default:())}
  let person(a,key)=a.at(key,default:"")
  let units(a)=a.at("affiliation_list",default:()).filter(u=>valid(u.name))
  let pool=people.map(units).flatten()
  let keys=pool.map(u=>u.name).dedup()
  let translated(k)=pool.filter(u=>u.name==k).map(u=>u.at("name_en",default:"")).find(valid)
  let num(k)=str(keys.position(n=>n==k)+1)
  let title=g("title")
  let cls(k)=k.replace(regex("[\s　]"),"")
  set document(title:title,author:people.map(a=>person(a,"name")).filter(valid))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:cn,lang:"zh",size:point,top-edge:point,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote.entry:set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:false)
  let unit-row(eng)={
    let found=keys.map(k=>(key:k, value:if eng {translated(k)}else{k})).filter(v=>valid(v.value))
    found.map(v=>if keys.len()>1 {[(#num(v.key)) #v.value]}else{[ #v.value]}).join(if eng {[; ]}else{[；]})
  }
  let people-row(eng)={
    let key=if eng {"name_en"}else{"name"}
    people.filter(a=>valid(person(a,key))).map(a=>{
      let marks=units(a).map(u=>u.name).dedup().map(num)
      [#person(a,key)#if keys.len()>1 and marks.len()>0 {super(marks.join(","))}]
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
      set text(font:font,size:note,top-edge:note,bottom-edge:0pt,lang:lang)
      set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:true)
      strong(label)
      contents
    })
  }
  let idnotes=if blind {()}else{
    (([收稿日期：],g("submitted_on")),([基金项目：],g("funding")),
      ([作者简介：],g("first_bio")),([通信作者：],g("corr_bio"))).filter(x=>valid(x.last()))
  }
  if valid(title) {
    center-line([#title#if idnotes.len()>0 {
      footnote(numbering:(_)=>[],idnotes.map(x=>[#x.first()#x.last()]).join(linebreak()))
    }],18pt,black,weight:"bold",below:9pt)
  }
  center-line(people-row(false),14pt,kai)
  center-line(unit-row(false),note,kai)
  field([摘要：],s("abstract"),kai,"zh")
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {field([关键词：],kw.join("；"),kai,"zh")}
  field([中图分类号：],g("clc"),cn,"zh")
  center-line(g("title_en"),18pt,en,weight:"bold",below:gap)
  center-line(people-row(true),14pt,en)
  center-line(unit-row(true),note,en)
  field([Abstract: ],s("abstract-en"),en,"en")
  let kwe=meta.at("keywords_en_list",default:())
  if kwe.len()>0 {field([Keywords: ],kwe.join("; "),en,"en")}
  set heading(numbering:(..ns)=>ns.pos().map(str).join("."))
  show heading:it=>context {
    let nums=counter(heading).at(it.location())
    let is-intro=it.level==1 and it.body.has("text") and cls(it.body.text)=="引言"
    if is-intro and it.numbering!=none {counter(heading).update(nums.slice(0,1).map(n=>n - 1))}
    let number=if is-intro or it.numbering==none or nums.first(default:0)==0 {[]}else{numbering(it.numbering,..nums)}
    let size=if it.level==1 {12pt}else{point}
    block(width:100%,sticky:true,above:gap,below:gap,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      text(font:if it.level<=2 {black}else{kai},size:size,top-edge:point,bottom-edge:0pt,
        weight:if it.level<=2 {"bold"}else{"regular"},[#number#if number!=[]{h(.5em)}#it.body])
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
  s("body")
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[参考文献])
    set text(font:cn,size:note,top-edge:note,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:line - note,spacing:line - note,justify:false)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:line - note,spacing:line - note); slots.at("bib_manual", default: none)}
    if refs.len()>0 {oni-bib-default(mode:"hanging",entries:refs,leading:line - note,entry-spacing:line - note)}
  }
}
