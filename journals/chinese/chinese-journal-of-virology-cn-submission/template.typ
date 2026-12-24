#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let eng(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or eng(u)!=none)).map(u=>units.position(x=>x.name==u.name)+1).dedup().sorted().map(str)
  let select-index(key,a)=has(get(key)) and str(get(key)).split(regex("[,，;； ]+")).contains(str(authors.position(x=>x==a)+1))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){
      let marks=if select-index("co_first_indices",a){"#"}else{""}
      let marks=marks+if select-index("corresponding_index",a){"*"}else{""}
      [#n#if ids(a,en:en).len()>0 or marks!=""{super(ids(a,en:en).join(",")+marks)}]
    }
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or eng(u)!=none).map(((i,u))=>[
    #(i+1). #if en{eng(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let centered(c,size:10.5pt,font:zh-serif,pitch:15.75pt,weight:"regular",gap:3.5pt)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:true,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:false)
      align(center,c)
    })
  }
  let para(c,size:10.5pt,font:zh-serif,pitch:15.75pt)=if has(c){
    block(width:100%,above:3pt,below:3pt,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:true)
      align(left,c)
    })
  }
  let abstract(en:false)={
    let keys=("purpose","method","result","conclusion")
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let suffix=if en{"_en"}else{""}
    let supplied=slot(if en{"abstract-en"}else{"abstract"})
    let pieces=()
    if has(supplied){pieces.push(supplied)}
    else{
      for (i,k) in keys.enumerate(){
        let v=get("abstract_"+k+suffix)
        if has(v){pieces.push([#strong[#labels.at(i)]#h(if en{.4em}else{2em})#v])}
      }
    }
    if pieces.len()>0{
      para([#strong[#if en{[Abstract: ]}else{[摘要：]}]#pieces.join([ ])],font:if en{latin-serif}else{zh-serif})
    }
  }
  let cnnotes=()
  let ennotes=()
  if signed{
    if has(get("received")) or has(get("accepted")){
      cnnotes.push([#if has(get("received")){[#strong[收稿日期：]#get("received")；]} #if has(get("accepted")){[#strong[接受日期：]#get("accepted")] }])
    }
    if has(get("funding")){cnnotes.push([#strong[基金项目：]#get("funding")])}
    if has(get("co_first")){cnnotes.push([#text("#")共同第一作者：#get("co_first")]);ennotes.push([#text("#")These authors have contributed equally to this work.])}
    if has(get("author_profile")){cnnotes.push([#strong[作者简介：]#get("author_profile")])}
    if has(get("corresponding")){cnnotes.push([#text("*")#strong[通信作者：]#get("corresponding")])}
    else{
      for a in authors.filter(a=>select-index("corresponding_index",a) and has(a.at("email",default:none))){
        cnnotes.push([#text("*")#strong[通信作者：]#a.name，#a.email])
      }
    }
    if has(get("funding_en")){ennotes.insert(0,[#strong[Funding: ]#get("funding_en")])}
    if has(get("corresponding_en")){ennotes.push([#text("*")#strong[Corresponding author: ]#get("corresponding_en")])}
  }
  let notes(items,font)=if items.len()>0{
    set text(font:font,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    line(length:30%,stroke:.45pt)
    for x in items{block(width:100%,x)}
  }
  if cnnotes.len()>0{
    context{
      let b=notes(cnnotes,zh-serif)
      if measure(b,width:146.5mm).height < 135pt{place(bottom,float:true,clearance:8pt,b)}
      else{b}
    }
  }
  centered(meta.title,size:18pt,font:zh-strong,pitch:24pt)
  centered(names(),size:14pt,font:zh-fangsong,pitch:19.5pt)
  if has(addresses()){centered([（#addresses()）],size:9pt,pitch:14pt)}
  abstract()
  if meta.keywords_list.len()>0{para([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("classification")) or has(get("document_code")){
    para([#if has(get("classification")){[中图分类号：#get("classification")]} #h(1em) #if has(get("document_code")){[文献标志码：#get("document_code")]}],size:9pt)
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{[]}
    else{numbering("1.1",..n.slice(1))}
  })
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,top-edge:14pt)
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if signed and has(slot("acknowledgements")){para([#strong[致谢]#linebreak()#slot("acknowledgements")],font:zh-kai,size:9pt)}
  if has(get("supplement_note")){para([#strong[补充材料]#linebreak()#get("supplement_note")])}
  if signed{
    if has(get("ethics")){para([#strong[伦理审批声明]#linebreak()#get("ethics")])}
    if has(get("contribution")){para([#strong[作者贡献声明]#linebreak()#get("contribution")])}
    if has(get("conflict")){para([#strong[作者利益冲突公开声明]#linebreak()#get("conflict")])}
    if has(get("ai_use")){para([#strong[AI使用声明]#linebreak()#get("ai_use")])}
  }
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:5.25pt,below:5.25pt,sticky:true,strong[参考文献])
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or has(get("abstract_purpose_en")) or meta.keywords_en_list.len()>0{
    if ennotes.len()>0{
      context{
        let b=notes(ennotes,latin-serif)
        if measure(b,width:146.5mm).height < 135pt{place(bottom,float:true,clearance:8pt,b)}
        else{b}
      }
    }
    centered(get("title_en"),font:latin-serif,size:14pt,weight:"bold",pitch:20pt)
    centered(names(en:true),font:latin-serif,size:10.5pt)
    if has(addresses(en:true)){centered([(#addresses(en:true))],font:latin-serif,size:9pt,pitch:14pt)}
    abstract(en:true)
    if meta.keywords_en_list.len()>0{para([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(slot("appendix")){
    heading(numbering:none)[补充材料]
    slot("appendix")
  }
}
