#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 { [#(i+1). ] }#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:9.7pt,font:zh-serif,pos:left,above:2pt,below:2pt,bold:false,inset:0pt)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,15.7pt-size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:54pt,top:91pt,bottom:62pt),
    numbering:none,footer:none,header:context {
      let p=counter(page).get().first()
      set text(size:8.2pt,font:zh-serif)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(1fr,3fr,1fr),
        align(left,if calc.rem(p,2)==0 {str(p)}else{[]}),
        align(center,[海洋地质与第四纪地质]),
        align(right,if calc.rem(p,2)==1 {str(p)}else{[]}))
      v(2pt);line(length:100%,stroke:.5pt)
    })
  set page(..frame,columns:2)
  set columns(gutter:16pt)
  set text(font:zh-serif,size:9.7pt,lang:"zh",top-edge:9.7pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:7.3pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  set footnote.entry(indent:0pt,clearance:8pt,gap:3pt)
  let notes=if named {
    let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，E-mail：#a.email])
    (
      if has(g("funding")) {[资助项目：#g("funding")]}else{none},
      if has(g("author_bio")) {[作者简介：#g("author_bio")]}else{none},
      if has(g("corresponding_details")) {[通信作者：#g("corresponding_details")]}
      else if corr.len()>0 {[通信作者：#corr.join([；])]}else{none},
      if has(g("received_date")) or has(g("revised_date")) {
        [#if has(g("received_date")) { [收稿日期：#g("received_date")] }#if has(g("revised_date")) { [；改回日期：#g("revised_date")] }]
      }else{none},
    ).filter(has)
  }else{()}
  let front=block(width:100%,{
    if has(g("doi")) {row([DOI：#g("doi")],size:9.7pt,bold:true)}
    row(meta.title,font:zh-strong,size:19.7pt,pos:center,bold:true,above:10pt,below:9pt)
    if authors.len()>0 {row(names(),font:zh-kai,size:13.1pt,pos:center,below:6pt)}
    if units.len()>0 {row(addresses(),size:8.2pt,pos:center,below:5pt)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:8.2pt,inset:20pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:8.2pt,inset:20pt)}
    if has(g("classification")) or has(g("document_code")) {
      row([#if has(g("classification")) { [#strong[中图分类号：]#g("classification")] }
        #if has(g("document_code")) { [　#strong[文献标识码：]#g("document_code")] }],size:8.2pt,inset:20pt)
    }
  })
  context {
    if measure(front,width:487pt).height>600pt {set page(..frame,columns:1);front}
    else {place(top,scope:"parent",float:true,clearance:12pt,front)}
  }
  if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:8pt,below:6pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show heading.where(level:1):set text(font:zh-strong,size:13.1pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:9.7pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:9.7pt,weight:"bold")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(scope:"parent"):f=>{f;place.flush()}
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.2pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.3pt)
  show table:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  set math.equation(numbering:"(1)",supplement:[式])
  slots.body
  if has(s("appendix")) {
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
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if tr.len()>0 and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        if v!=none and e.lang=="zh" {e.insert("body",[#e.body #text(font:latin-serif,[\[#v.last()\]])])}
        e
      })
      set text(size:7.3pt)
      render-bib(s("bib_manual"),size:7.3pt,leading:3.5pt)
      oni-bib-default(entries:entries,leading:3.5pt)
    }else{render-bib(s("bibliography"),size:7.3pt,leading:3.5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    let tail=block(width:100%,{
      if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:13.1pt,pos:center,bold:true,above:12pt,below:7pt)}
      if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,size:9.7pt,pos:center)}
      if units.any(u=>enunit(u)!=none) {row(addresses(en:true),font:latin-serif,size:8.2pt,pos:center)}
      if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:9.7pt,inset:12pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9.7pt,inset:12pt)}
    })
    pagebreak(weak:true)
    set page(..frame,columns:1)
    tail
  }
  if has(s("other")) {s("other")}
}
