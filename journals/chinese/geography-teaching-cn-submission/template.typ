#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let get(k) = meta.at(k,default:"")
  let aff = authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(s=>s!="").dedup()
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  let funding = named and get("funding")!=""
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:3.17cm,y:2.54cm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:2.1pt,spacing:2.1pt)
  let plain(c) = {set par(first-line-indent:0pt,justify:false);c}
  let tag(k,c) = {
    set text(font:zh-kai)
    [#text(font:zh-sans,k)#c]
    parbreak()
  }
  set heading(numbering:(..ns)=>{
    let p=ns.pos()
    if p.len()==1 {numbering("一、",p.last())} else if p.len()==2 {numbering("1.",p.last())} else if p.len()==3 {numbering("(1)",p.last())} else {numbering("a)",p.last())}
  })
  show heading:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:2.1pt,below:2.1pt,sticky:true)
  show heading: it=>pad(left:21pt,it)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"bold")
  set footnote(numbering:n=>{
    if funding and n==1 {"*"}
    else if contacts.len()>0 and n==(if funding {2}else{1}) {if funding {"**"}else{"*"}}
    else {let k=n - int(funding) - int(contacts.len()>0);if k>=1 and k<=20 {str.from-unicode(9311+k)}else{numbering("1",calc.max(1,k))}}
  })
  set footnote.entry(separator:line(length:32%,stroke:.5pt),gap:3.6pt,clearance:10pt)
  show footnote.entry:set text(font:zh-kai,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2.1pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,align:left+top,inset:(x:2pt,y:2pt))
  show table:set text(font:zh-kai,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  align(center,plain([#text(font:zh-sans,size:18pt,meta.title)#if funding {footnote(get("funding"))}]))
  if get("subtitle")!="" {align(center,plain(text(font:zh-fangsong,size:18pt,[——#get("subtitle")])))}
  if named and authors.len()>0 {
    let fmt(a)={
      let nm=if a.name.match(regex("^\\p{Han}{2}$"))!=none {a.name.clusters().join("　")}else{a.name}
      let nums=a.affiliation_list.filter(u=>u.name!="" and u.name in aff).map(u=>aff.position(n=>n==u.name)+1).dedup()
      [#nm#if aff.len()>1 and nums.len()>0 {super(nums.map(str).join(","))}#if contacts.len()>0 and a==contacts.first() {footnote([通信作者：#contacts.map(a=>[#a.name#if a.at("email",default:"")!="" {[，#a.email]}]).join("；")])}]
    }
    align(center,plain(text(font:zh-sans,[#authors.map(fmt).join("　")])))
    if aff.len()>0 {
      align(center,plain([（#aff.enumerate().map(((i,u))=>if aff.len()>1 {[#(i+1). #u]}else{u}).join("; ")）]))
    }
  }
  if "abstract" in slots {v(12.6pt);tag([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0 {tag([关键词：],meta.keywords_list.join("；"));v(12.6pt)}
  show quote.where(block:true):set text(font:zh-kai)
  slots.body
  if "appendix" in slots {render-appendix(slots.appendix)}
  if named and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
  let independent-title(title)={
    show heading.where(level:1):set text(size:10.5pt)
    heading(level:1,numbering:none,title)
  }
  if "article-notes" in slots {independent-title([注释：]);text(font:zh-kai,slots.at("article-notes"))}
  let manual=slots.at("bib_manual", default: none)
  if manual not in (none,[],[ ],"") or slots.bib_entries.len()>0 {
    independent-title([参考文献：])
    {
      set text(font:zh-kai,size:10.5pt)
      if slots.bib_entries.len()>0 {
        for e in slots.bib_entries {
          [#if e.label!=none {e.label}#e.body#if e.target!=none {label(e.target)}]
          parbreak()
        }
      }
      if manual not in (none,[],[ ],""){manual}
    }
  }
  if "supplement-notes" in slots {heading(level:2,numbering:none)[说明：];text(font:zh-kai,slots.at("supplement-notes"))}
  if get("title_en")!="" or "abstract-en" in slots {
    {
      set text(font:latin-serif,lang:"en",size:10.5pt)
      set par(first-line-indent:0pt,justify:false,leading:2.1pt,spacing:2.1pt)
      if get("title_en")!="" {
        let names=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>a.name_en)
        block(sticky:true,text(font:zh-serif,size:16pt,[#get("title_en")#if get("subtitle_en")!="" {[ — #get("subtitle_en")]}#if names.len()>0 {[…………#names.join(", ")]}]))
        parbreak()
      }
      if "abstract-en" in slots {[Abstract: #slots.at("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0 {[Keywords: #meta.keywords_en_list.join("; ")]}
    }
  }
}
