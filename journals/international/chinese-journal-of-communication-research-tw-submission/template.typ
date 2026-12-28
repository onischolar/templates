#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[表#counter(figure.where(kind:table)).display()（續）];v(4pt)})})
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind and g("submission_part") == "cover"
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  let note-label(n)=label("cjcr-endnote-"+str(n))
  set footnote(numbering:"1")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),str(n)))
  }
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: right + bottom)
  let lead = 2.4pt
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let line-row(value, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, region: if en { none } else { "TW" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  if named{
    line-row(meta.title,fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:14pt)
    field([姓名：],authors.map(a=>a.name).join("，"))
    field([任職機構：],addresses())
    field([職稱／身分：],g("author_bio"))
    field([E-mail：],g("contact"))
    field([電話：],g("telephone"))
    field([通訊處：],g("address"))
    field([資助項目：],g("funding"))
    field([相關說明：],s("acknowledgements"))
  }else{
  line-row(meta.title,fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:10pt)
  field([中文摘要：],s("abstract"))
  if meta.keywords_list.len()>0{field([關鍵詞：],meta.keywords_list.join("、"))}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    let d=n.len()
    if d>=6 {
      let stem=("甲","乙","丙","丁","戊","己","庚","辛","壬","癸").at(k - 1,default:str(k))
      if d==6 {stem+"、"}else{"（"+stem+"）"}
    }else{
      let f=("壹、","一、","（一）","1、","（1）").at(d - 1)
      if d==1{str(numbering(f,k)).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")}else{numbering(f,k)}
    }
  },supplement:[節])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:14.4pt,below:2.4pt)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [圖])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [：])
  show figure.caption: set text(font: zh-serif, size: 12pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  context{
    let notes=query(footnote)
    if notes.len()>0{
      heading(numbering:none)[註釋]
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set par(first-line-indent:0pt,hanging-indent:2em)
          [#n.#note-label(n) #f.body]
        })
      }
    }
  }
  let bib=s("bibliography")
  if has(bib){heading(numbering:none)[參考書目];render-bib(bib,size:12pt,leading:2.4pt,entry-spacing:2.4pt,hanging-indent:2em)}
  if has(s("appendix")){pagebreak(weak:true);{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-count=ap-items.filter(x=>x.func()==heading and x.depth==1).len()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let nums=ns.pos()
        if nums.len()==1 {
          if ap-count<=1 {[附錄]}else{[附錄#numbering("一",nums.first())]}
        }else{[附錄#if ap-count>1{numbering("一",nums.first())}#numbering("（一）",nums.last())]}
      },supplement:[附錄])
      if ap-count==0 {
        heading(numbering:none)[附錄]
        counter(heading).update(1)
        ap-content
      }else{
        let started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if started{pagebreak(weak:true)}
            started=true
          }
          it
        }
      }
    }}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    line-row(g("title_en"),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center,gap:8pt)
    field([Abstract: ],s("abstract-en"),en:true)
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join(", "),en:true)}
  }
  }
}
