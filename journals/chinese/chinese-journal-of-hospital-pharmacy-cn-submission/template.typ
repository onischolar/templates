#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig],table:[Tab]),layout:p=>{
    let caption=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:10pt,weight:"regular",top-edge:10pt)
      set par(first-line-indent:0pt,leading:7pt,justify:false)
      set align(left)
      show figure.caption:set align(left)
      if p.kind==table{
        show figure.caption:set text(weight:"bold")
        show block.where(above:0.35em):set text(font:latin-serif,weight:"regular")
        p.captions
      }else{p.captions}
    })
    if p.above{p.words;caption;p.body}else{p.body;caption}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(font:zh-serif,size:10pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #(i+1). #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let byline(en:false)=if has(names(en:en)){
    if en{[#names(en:true)#if has(address(en:true)){[ (#address(en:true))]}]}
    else{[#names()#if has(address()){[（#address()）]}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:85.05pt,right:70.9pt,top:72pt,bottom:72pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let row(c,fs:10.5pt,face:zh-serif,gap:4pt,pitch:23.4pt,indent:0pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:true)
      c
    })
  }
  let abstract-parts(en:false)={
    let pairs=if en{(("purpose","OBJECTIVE"),("method","METHODS"),("result","RESULTS"),("conclusion","CONCLUSION"))}
      else{(("purpose","目的："),("method","方法："),("result","结果："),("conclusion","结论："))}
    pairs.filter(((k,l))=>has(get("abstract_"+k+if en{"_en"}else{""}))).map(((k,l))=>[#strong(l) #get("abstract_"+k+if en{"_en"}else{""})]).join([ ])
  }
  row(meta.title,fs:14pt,weight:"bold",pitch:28pt,gap:10pt,sticky:true)
  row(byline(),gap:10pt)
  if has(slot("abstract")) or has(abstract-parts()){
    row([#strong[【摘要】] #slot("abstract") #abstract-parts()])
  }
  if meta.keywords_list.len()>0{row([#strong[【关键词】] #meta.keywords_list.join("；")])}
  if ("classification","document_code","article_number").any(k=>has(get(k))){
    row((
      ("classification","中图分类号"),
      ("document_code","文献标识码"),
      ("article_number","文章编号"),
    ).filter(((k,l))=>has(get(k))).map(((k,l))=>[#strong[【#l】] #get(k)]).join([　]))
  }
  row(get("title_en"),fs:11pt,face:latin-serif,weight:"bold",gap:10pt,pitch:23.4pt,sticky:true)
  row(byline(en:true),face:latin-serif,gap:10pt)
  if has(slot("abstract-en")) or has(abstract-parts(en:true)){
    row([#strong[ABSTRACT: ]#slot("abstract-en") #abstract-parts(en:true)],face:latin-serif)
  }
  if meta.keywords_en_list.len()>0{row([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12.9pt,justify:false)
  show heading:set block(above:12.9pt,below:12.9pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.body in ([引言],[前言],[序言]){
      counter(heading).update(0)
      h.body
    }else{h}
  }
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([#strong[致谢：] #slot("acknowledgements")],indent:2em)}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if has(slot("bibliography")) or has(slot("bib_manual")){
    row(strong[参考文献：],sticky:true)
    {
      set par(justify:false)
      render-bib(slot("bibliography"),size:10.5pt,leading:12.9pt,hanging-indent:0pt)
    }
  }
  if not meta.is_blind{
    if has(get("received")){row([收稿日期：#get("received")])}
    if has(get("funding")){row([#strong[【基金项目】]#get("funding")])}
    if has(get("author_profile")){row([#strong[【作者简介】]#get("author_profile")])}
    if has(get("corresponding")){row([#strong[【通讯作者】]#get("corresponding")])}
    for a in authors.filter(a=>has(a.at("email",default:""))){
      row([#a.name E-mail: #a.email])
    }
  }
}
