#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let en=meta.lang_code=="en"
  let L(c,e)=if en{e}else{c}
  let face=L(zh-serif,latin-serif)
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  let enunit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let contact=if named and has(m("corresponding_bio")){[#L([通讯作者：],[Corresponding author: ])#m("corresponding_bio")]}else if named{
    let emails=people.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}，E-mail: #a.email])
    if emails.len()>0{[#L([通讯作者：],[Corresponding author: ])#emails.join([; ])]}else{none}
  }else{none}
  let first-corresponding=people.position(a=>a.at("corresponding",default:false))
  let byline(english:false,primary:false)=people.enumerate().map(((i,a))=>{
    let n=if english and has(a.at("name_en",default:"")){a.name_en}else if not english or primary{a.name}else if a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{a.name}else{""}
    let ns=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[
      #n#if a.at("corresponding",default:false){
        if primary and i==first-corresponding and has(contact){footnote(numbering:_=>text("†"),contact)}else{super([†])}
      }#if orgs.len()>1 and ns.len()>0{super(ns.join(","))}
    ]}
  }).filter(has).join(h(1.6em))
  let addresses(english:false,primary:false)=orgs.enumerate().filter(((i,n))=>not english or primary or enunit(n)!=none).map(((i,n))=>[
    #if orgs.len()>1{super(str(i+1))}#if english and enunit(n)!=none{enunit(n).name_en}else{n}
  ]).join(linebreak())
  let short=if has(m("running_title")){m("running_title")}else{meta.title}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,top:48mm,bottom:30mm),numbering:none,header-ascent:30pt,header:context{
    let n=counter(page).get().first()
    set text(font:face,size:7.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    set par.line(numbering:none)
    if n==1{
      grid(columns:(1fr,1.5fr),align:(left+top,right+top),[应用概率统计],[Chinese Journal of Applied Probability and Statistics#if named and has(m("doi")){linebreak();[doi: #m("doi")]}])
    }else{
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),
        if calc.even(n){str(n)}else{[]},
        if calc.even(n){L([应用概率统计],[Chinese Journal of Applied Probability and Statistics])}else{short},
        if calc.odd(n){str(n)}else{[]})
      line(length:100%,stroke:.5pt)
    }
  })
  set text(font:face,size:10.5pt,lang:L("zh","en"),top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.55pt,spacing:6.55pt,justify:true)
  let front(c,size:9pt,font:face,weight:"regular",where:left,sticky:false,above:0pt,below:5pt,lead:5pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
      set par.line(numbering:none)
      align(where,c)
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:15%,stroke:.5pt),indent:0pt,gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:set par.line(numbering:none)
  let fund=if named and has(m("funding")){[#L([基金项目：],[Funding: ])#m("funding")]}else{none}
  let dates=if named{(
    if has(m("received_date")){[#L([收稿日期：],[Received: ])#m("received_date")]},
    if has(m("revised_date")){[#L([修回日期：],[Revised: ])#m("revised_date")]},
    if has(m("accepted_date")){[#L([录用日期：],[Accepted: ])#m("accepted_date")]},
  ).filter(has)}else{()}
  front([#meta.title#if has(fund){footnote(numbering:_=>text("*"),fund)}],size:18pt,font:L(zh-strong,latin-serif),weight:"bold",where:center,sticky:true,above:16pt,below:18pt,lead:10pt)
  if people.len()>0{
    front([#byline(english:en,primary:true)#if first-corresponding==none and has(contact){footnote(numbering:_=>[],contact)}#if dates.len()>0{footnote(numbering:_=>[],dates.join([；]))}],size:12pt,font:L(zh-kai,latin-serif),where:center,sticky:true,below:3pt)
  }else{
    if has(contact){footnote(numbering:_=>[],contact)}
    if dates.len()>0{footnote(numbering:_=>[],dates.join([；]))}
  }
  if has(fund) or has(contact) or dates.len()>0{counter(footnote).update(0)}
  if orgs.len()>0{front(addresses(english:en,primary:true),size:L(9pt,7.5pt),font:L(zh-kai,latin-serif),where:center,sticky:true,below:14pt,lead:5pt)}
  block(width:100%,inset:(x:14.2pt),{
    let title-font=L(zh-strong,latin-serif)
    let abstract-font=L(zh-fangsong,latin-serif)
    let primary-ab=if en and has(s("abstract-en")){s("abstract-en")}else if not en and not has(s("abstract")){s("abstract-zh")}else{s("abstract")}
    if has(primary-ab){front([#text(font:title-font,weight:"bold")[#L([摘　要：],[Abstract: ])]#primary-ab],font:abstract-font,below:1pt)}
    let kw=if en and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{front([#text(font:title-font,weight:"bold")[#L([关键词：],[Keywords: ])]#kw.join("; ")],font:abstract-font,below:1pt)}
    let cl=if en{m("ams")}else{m("classification")}
    if has(cl){front([#text(font:title-font,weight:"bold")[#L([中图分类号：],[2020 Mathematics Subject Classification: ])]#cl],font:abstract-font,below:2pt)}
    if named and has(m("citation_text")){
      line(length:100%,stroke:.45pt)
      front([#strong(L([英文引用格式：],[Citation: ]))#m("citation_text")],font:latin-serif,below:1pt)
      line(length:100%,stroke:.45pt)
    }
  })
  v(24pt)
  let line-numbers=m("line_numbers")!="hide"
  set par.line(numbering:if line-numbers {n=>text(font:latin-serif,size:6.5pt,str(n))}else{none},number-margin:left,number-align:right,number-clearance:10pt,numbering-scope:"page")
  set heading(numbering:"1.1.1")
  show heading:set text(font:L(zh-strong,latin-serif),size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6.55pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:L([图],[Figure]))
  show figure.where(kind:table):set figure(supplement:L([表],[Table]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:face,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set par.line(numbering:none)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set par.line(numbering:none)
  set math.equation(numbering:"(1)",supplement:L([式],[Equation]))
  // Advance peer counters whenever a shared statement appears. The actual
  // native statement, label and cross-reference remain intact.
  let shared=("theorem","lemma","proposition","corollary")
  let sync(it)={
    for k in shared.filter(k=>k!=it.kind){counter(figure.where(kind:k)).step()}
    it
  }
  show figure.where(kind:"theorem"):sync
  show figure.where(kind:"lemma"):sync
  show figure.where(kind:"proposition"):sync
  show figure.where(kind:"corollary"):sync
  if has(s("body")){s("body")}
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(numbering:n=>[#L([附录],[Appendix]) #numbering("A",n):])
    let an(n)=numbering("A.1",calc.max(counter(heading).get().first(),1),n)
    show figure.where(kind:image):set figure(numbering:an)
    show figure.where(kind:table):set figure(numbering:an)
    set math.equation(numbering:n=>[(#an(n))])
    let app=s("appendix")
    let children=app.fields().at("children",default:(app,))
    for it in children{
      if it.func()==heading and it.fields().at("depth",default:it.fields().at("level",default:1))==1 and it.fields().at("outlined",default:true){
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[#L([致谢],[Acknowledgements])];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    heading(numbering:none)[#L([参考文献],[References])]
    set par(justify:false)
    render-bib(refs,size:9pt,leading:4pt,entry-spacing:4pt)
  }
  let other-title=if en{m("title_zh")}else{m("title_en")}
  let other-ab=if en{if has(s("abstract-zh")){s("abstract-zh")}else if has(s("abstract-en")){s("abstract")}else{none}}else{s("abstract-en")}
  let other-kw=if en{m("keywords_zh")}else{meta.keywords_en_list.join("; ")}
  let other-cl=if en{m("classification")}else{m("ams")}
  if has(other-title) or has(other-ab) or has(other-kw) or has(other-cl){
    set par.line(numbering:none)
    v(22pt)
    let f=L(latin-serif,zh-serif)
    if has(other-title){front(other-title,size:L(14pt,18pt),font:L(latin-serif,zh-strong),weight:"bold",where:center,sticky:true,below:10pt,lead:9pt)}
    if people.len()>0 and has(byline(english:not en)){front(byline(english:not en),size:L(10.5pt,12pt),font:f,where:center,sticky:true,below:4pt)}
    if has(addresses(english:not en)){front(addresses(english:not en),size:L(9pt,7.5pt),font:f,where:center,sticky:true,below:10pt)}
    if has(other-ab){front([#strong(L([Abstract: ],[摘要：]))#other-ab],size:L(9pt,10.5pt),font:L(latin-serif,zh-fangsong))}
    if has(other-kw){front([#strong(L([Keywords: ],[关键词：]))#other-kw],size:L(9pt,10.5pt),font:f)}
    if has(other-cl){front([#strong(L([2020 Mathematics Subject Classification: ],[中图分类号：]))#other-cl],size:L(9pt,10.5pt),font:f)}
  }
  if has(s("abstract")) and has(s(if en {"abstract-en"} else {"abstract-zh"})) and s("abstract")!=s(if en {"abstract-en"} else {"abstract-zh"}) {
    block(width:100%,text(style:"italic",if en {"Both English abstract fields contain text. The other version is retained in your manuscript. Clear the English-specific abstract field to use it."}
      else if meta.at("lang",default:"zh-CN")=="zh-TW" {"兩個中文摘要欄都有內容。目前使用主摘要；若要改用中文專用欄，請清空主摘要。"}
      else {"两个中文摘要栏都有内容。当前使用主摘要；如需改用中文专用栏，请清空主摘要。"}))
  }
}
