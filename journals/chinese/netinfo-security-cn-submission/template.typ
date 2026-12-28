#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=15.6pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:36pt,right:37.3pt,top:31.15pt,bottom:36pt),numbering:"1")
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",style:"normal",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
    let corresponding=false
    [#name#if ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]
  }).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let txt=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(txt){[#(i+1). #txt]}
  }).filter(has).join(linebreak())
  let contacts=authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
    .map(a=>a.at("email",default:"")).filter(has).dedup().join("; ")
  row(meta.title,size:18pt,p:24pt,pos:center,below:7pt,sticky:true)
  if authors.len()>0{
    row(names(),size:14pt,p:19pt,pos:center,below:4pt)
    if has(address()){row([(#address())],size:10.5pt,pos:center,below:6pt)}
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")],above:pitch/2)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("classification")) or has(g("document_code")){
    row([#if has(g("classification")){[中图分类号：#g("classification")]} #if has(g("document_code")){[文献标志码：#g("document_code")]}])
  }
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:16pt,p:20pt,pos:center,weight:"bold",above:9pt,below:6pt,sticky:true)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),font:latin-serif,size:12pt,p:17pt,pos:center,below:4pt)}
  if authors.len()>0 and has(address(en:true)){row([(#address(en:true))],font:latin-serif,size:10.5pt,pos:center,below:6pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,above:5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  set heading(numbering:"1.1")
  show heading.where(level:1):it=>if it.body in ([引言],[绪论],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none,outlined:false)[0 #it.body]
  }else{it}
  show heading:set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:15pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  set table(align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(size:sz)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:sz)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  s("body")
  if has(s("appendix")){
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
  if named{
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:pitch/2)}
    if has(g("funding")){row([基金项目：#g("funding")],above:pitch)}
    if has(s("biography")){row([作者简介：#s("biography")])}
    if has(g("corresponding_author")){row([通信作者：#g("corresponding_author")])}
    else if has(contacts){row([通信作者：#contacts])}
    if has(g("author_contact")){row([作者联系信息：#g("author_contact")])}
  }
  if has(s("bibliography")){
    row([参考文献],size:14pt,weight:"bold",above:pitch,below:5pt,sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:10.5pt,leading:5.1pt)}
      let entries=g("reference_entries").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      for e in slots.bib_entries{
        let edit=entries.find(x=>x.first()==e.key)
        let body=if edit==none{e.body}else{text(edit.last())}
        [#block(width:100%,grid(columns:(24pt,1fr),align:left+top,
           if e.label==none{str(e.index)}else{e.label},body))#if e.target!=none{label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,hanging-indent:24pt)}
  }
}
