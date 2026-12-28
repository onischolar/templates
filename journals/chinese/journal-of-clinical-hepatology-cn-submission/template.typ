#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:9.2pt,top-edge:9.2pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
      set align(center)
      show block:set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    let note=if p.note!=none{block(width:100%,above:2pt,align(left,text(font:zh-serif,size:8.8pt,p.note)))}
    if p.above{p.words;cap;p.body;note}else{p.body;note;cap}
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
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let frame=(paper:"a4",margin:(x:52pt,y:53pt),numbering:"1",number-align:right+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:15.5pt)
  set text(font:zh-serif,size:9.8pt,lang:"zh",top-edge:9.8pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  let row(c,fs:9.2pt,face:zh-serif,gap:2pt,pitch:14.8pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:true)
      align(left,c)
    })
  }
  let structured(en:false)={
    let fields=if en{(("purpose","Objective"),("method","Methods"),("result","Results"),("conclusion","Conclusion"))}else{(("purpose","目的"),("method","方法"),("result","结果"),("conclusion","结论"))}
    fields.filter(((k,l))=>has(get("abstract_"+k+if en{"_en"}else{""}))).map(((k,l))=>[#strong(l) #get("abstract_"+k+if en{"_en"}else{""})]).join([　])
  }
  let front={
    row(meta.title,fs:16.9pt,weight:"bold",gap:12pt,pitch:24pt,sticky:true)
    row(names(),fs:10.3pt,face:zh-kai,pitch:16pt,gap:5pt)
    for (i,u) in units.enumerate(){row([#if units.len()>1{[#(i+1). ]}#u.name],fs:9.8pt,face:zh-kai,pitch:16pt)}
    if not meta.is_blind{
      if has(get("corresponding")){row([通信作者：#get("corresponding")],fs:9.8pt,face:zh-kai,pitch:16pt)}
      else{
        for a in authors.filter(a=>has(a.at("email",default:""))){row([#a.name　E-mail: #a.email],face:zh-kai)}
      }
    }
    if has(slot("abstract")) or has(structured()){row([#text(font:zh-strong)[摘要：]#slot("abstract") #structured()],gap:5pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
    if not meta.is_blind and has(get("funding")){row([#text(font:zh-strong)[基金项目：]#get("funding")])}
    if has(get("trial")){row([#text(font:zh-strong)[临床试验注册：]#get("trial")])}
    row(get("title_en"),fs:10pt,face:latin-serif,weight:"bold",gap:7pt,pitch:15pt,sticky:true)
    if has(names(en:true)){row(emph(names(en:true)),fs:9.2pt,face:latin-serif)}
    for (i,u) in units.enumerate(){
      if en-unit(u)!=none{row([#if units.len()>1{[#(i+1). ]}#emph(en-unit(u).name_en)],face:latin-serif)}
    }
    if not meta.is_blind and has(get("corresponding_en")){row([#emph[Corresponding author: ]#get("corresponding_en")],face:latin-serif)}
    if has(slot("abstract-en")) or has(structured(en:true)){row([#strong[Abstract: ]#slot("abstract-en") #structured(en:true)],face:latin-serif,gap:5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
    if not meta.is_blind and has(get("funding_en")){row([#strong[Research funding: ]#get("funding_en")],face:latin-serif)}
    if has(get("trial_en")){row([#strong[Trial registration: ]#get("trial_en")],face:latin-serif)}
  }
  context{
    if measure(front,width:491.3pt).height < 610pt{
      place(top,scope:"parent",float:true,clearance:10pt,front)
    }else{
      set page(..frame,columns:1)
      front
    }
  }
  show footnote.entry:set text(font:zh-serif,size:8.8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-strong,size:9.8pt,weight:"bold")
  show heading.where(level:1):set block(above:5.75pt,below:5.75pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.75pt,justify:false)
  show heading.where(level:2):h=>text(font:zh-kai,size:9.8pt,[#counter(heading).display(h.numbering)　#h.body　])
  show heading.where(level:3):h=>text(font:zh-kai,size:9.8pt,[#counter(heading).display(h.numbering)　#h.body　])
  show heading.where(level:4):h=>text(font:zh-kai,size:9.8pt,[#counter(heading).display(h.numbering)　#h.body　])
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9.2pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  oni-run-in-headings(slot("body"),levels:(2,3,4))
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:9.8pt)}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(slot("appendix")){
    render-appendix(slot("appendix"),flow:x=>oni-run-in-headings(x,levels:(2,3,4)))
  }
  if not meta.is_blind{
    for (k,l) in (("ethics","伦理学声明"),("conflict","利益冲突声明"),("contribution","作者贡献声明")){
      if has(get(k)){row([#text(font:zh-strong)[#l：]#get(k)],fs:9.2pt)}
    }
  }
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:7pt,below:4pt,sticky:true,text(font:zh-strong,size:9.8pt)[参考文献：])
    render-bib(slot("bibliography"),size:8.5pt,leading:4.25pt,hanging-indent:1.5em)
  }
}
