#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{p.words;align(left,p.captions)})
    let note=if p.note!=none{block(width:100%,above:2pt,align(left,text(size:7.28pt,p.note)))}
    if p.above{cap;align(center,p.body);note}else{align(center,p.body);note;cap}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let en-unit(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,english:false)=a.affiliation_list.filter(u=>has(u.name) and (not english or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(english:false)=authors.map(a=>{
    let n=a.at(if english{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,english:english).len()>0{super(ids(a,english:english).join(","))}]}
  }).filter(has).join(if english{[, ]}else{[，]})
  let address(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if english{en-unit(u).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(left:51pt,right:52.45pt,top:66pt,bottom:64pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:21.7pt)
  set text(font:zh-serif,size:9.7pt,top-edge:9.7pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6.02pt,spacing:6.02pt,justify:true)
  let row(c,fs:8.25pt,face:zh-serif,where:left,gap:3pt,weight:"regular",inset:0pt,pitch:13.2pt)=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,justify:where==left,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs))
      align(where,c)
    })
  }
  let front={
    if has(get("section")){row([◇ #get("section") ◇],face:zh-strong,fs:10.5pt)}
    row(meta.title,fs:16.98pt,face:zh-serif,weight:"bold",where:center,gap:7pt,pitch:24pt)
    if has(names()){row(names(),fs:11.16pt,face:zh-kai,where:center,pitch:17pt)}
    if has(address()){row([（#address()）],where:center,pitch:14.3pt,inset:12pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘要：]#slot("abstract")],inset:21pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:21pt)}
    if has(get("classification")) or has(get("document_code")){
      row([
        #if has(get("classification")){[中图分类号：#get("classification")　]}
        #if has(get("document_code")){[文献标志码：#get("document_code")]}
      ],inset:21pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,weight:"bold",where:center,gap:6pt,pitch:17pt)}
    if has(names(english:true)){row(names(english:true),fs:9.7pt,face:latin-serif,where:center,pitch:15pt)}
    if has(address(english:true)){row([(#address(english:true))],face:latin-serif,where:center,pitch:14.3pt,inset:12pt)}
    if has(slot("abstract-en")){row([#strong[ABSTRACT: ]#slot("abstract-en")],face:latin-serif,pitch:13.2pt,inset:21pt)}
    if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],face:latin-serif,inset:21pt)}
  }
  let notes-list=()
  if authors.len()>0{
    let dates=(("received","收稿日期"),("revised","修回日期")).filter(((k,_))=>has(get(k))).map(((k,label))=>[#strong[#label：]#get(k)])
    if dates.len()>0{notes-list.push(dates.join([　]))}
    for (k,l) in (("funding","基金项目"),("funding_en","Supported by"),("corresponding","通信作者")){
      if has(get(k)){notes-list.push([#strong[#l：]#get(k)])}
    }
    for a in authors{if has(a.at("email",default:"")){notes-list.push([#a.name　E-mail: #a.email])}}
  }
  let notes={
    if notes-list.len()>0{
      line(length:30%,stroke:.5pt)
      for n in notes-list{row(n,fs:7.28pt,pitch:11pt,gap:1pt)}
    }
  }
  context{
    let w=491.8pt
    if measure(front,width:w).height+measure(notes,width:w).height > 610pt{
      set page(..frame,columns:1)
      if notes-list.len()>0 and measure(notes,width:w).height < 180pt{
        place(bottom,float:true,clearance:7pt,notes)
        front
      }else{front;notes}
    }else{
      place(top,scope:"parent",float:true,clearance:6.02pt,front)
      if notes-list.len()>0{place(bottom,scope:"parent",float:true,clearance:7pt,notes)}
    }
  }
  set footnote.entry(separator:line(length:32%,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(size:7.28pt,top-edge:7.28pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.72pt,spacing:3.72pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:9.7pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt,top-edge:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:6.02pt,justify:false)
  show heading:set block(above:6.02pt,below:6.02pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.body in ([引言],[序言],[前言]){counter(heading).update(0)}
    else{h}
  }
  show enum:set enum(numbering:"①")
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(font:zh-serif,size:7.28pt,top-edge:7.28pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.0pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure:set block(above:6.02pt,below:6.02pt)
  set table(align:left+top)
  show table.cell:set text(size:8.25pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.95pt,spacing:4.95pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if has(get("ethics")){row([伦理声明：#get("ethics")],fs:9.7pt,pitch:15.72pt)}
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:9.7pt,pitch:15.72pt)}
  if has(slot("appendix")){
    let appendix-content = slot("appendix")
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
  if has(slot("bib_manual")) or has(slot("bibliography")){
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:8.25pt)[参考文献：])
    render-bib(slot("bibliography"),size:7.28pt,leading:4.0pt,hanging-indent:1.5em)
  }
}
