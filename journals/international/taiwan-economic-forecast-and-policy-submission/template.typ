#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let en = meta.lang_code == "en"
  let m(k) = meta.at(k, default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c) = c not in (none,"",[])
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let face = if en {latin-serif} else {zh-serif}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.35in}else{2em},all:true),leading:8.7pt,spacing:8.7pt,justify:false)
  set footnote.entry(separator:line(length:42%,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)

  let row(c, f:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt) = if has(c) {
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:f,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:false)
      align(pos,c)
    })
  }
  let front(t,kw,trans:false) = {
    let foreign = if trans {not en} else {en}
    let f = if foreign {latin-serif} else {zh-serif}
    let local(c) = if en and trans {oni-passage("zh-TW",c)} else {c}
    let info = {
      if has(m("corresponding")) {if en {[Corresponding author: ]}else{[聯繫作者：]};m("corresponding");linebreak()}
      if has(m("contact")){m("contact");linebreak()}
      if has(m("funding")){m("funding");linebreak()}
      if has(s("acknowledgements")){s("acknowledgements")}
    }
    let star = named and not trans and has(info)
    let note = named and not trans and has(m("title_note"))
    row(local([#t#if note{footnote(numbering:_=>"†",m("title_note"))}]),f:f,size:22pt,weight:"bold",pos:center,above:45pt,below:30pt,sticky:true)
    for (i,a) in authors.enumerate() {
      let n = if trans and not en {a.at("name_en",default:"")}else{a.name}
      let display-name = if has(n){n}else{a.name}
      let is-corr = a.name == m("corresponding") or (not has(m("corresponding")) and i == 0)
      row(local([#display-name#if star and is-corr {footnote(numbering:_=>"*",info)}]),f:f,size:15pt,pos:center,above:10pt,below:3pt,sticky:true)
      for u in a.at("affiliation_list",default:()) {
        let v = if trans and not en {u.at("name_en",default:"")} else {u.name}
        if has(v) {row(local(v),f:f,size:12pt,pos:center,above:0pt,below:3pt)}
      }
    }
    if star and has(m("corresponding")) and not authors.any(a=>a.name==m("corresponding")) {row(footnote(numbering:_=>"*",info),f:f)}
    if has(kw) {row(local([#strong(if foreign{[Keywords: ]}else{[關鍵詞：]})#kw]),f:f,above:24pt)}
    if has(m("jel")) {row(local([#strong(if foreign{[JEL Classification No.: ]}else{[JEL 分類代號：]})#m("jel")]),f:f)}
  }
  let kw = meta.keywords_list.join(if en{", "}else{"、"})
  front(meta.title,kw)
  if has(s("abstract")){
    pagebreak(weak:true)
    row(if en{[Abstract]}else{[摘　要]},size:16pt,weight:"bold",pos:center,above:12pt,below:18pt,sticky:true)
    row(s("abstract"),indent:if en{.35in}else{2em})
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。])}
  }

  let all = s("bib_entries")
  let entries = if all==none{()}else{all}
  let manual = s("bib_manual")
  let full = has(s("body")) or has(s("appendix")) or entries.len()>0 or has(manual) or has(s("figures")) or has(s("tables")) or has(s("notes"))
  if full {
    pagebreak(weak:true)
    set page(numbering:"1",number-align:bottom+center)
    counter(page).update(1)
    counter(footnote).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
    show heading:set text(font:face,size:14pt,weight:"bold")
    show heading.where(level:2):set text(size:12pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
    show figure:set block(above:8pt,below:8pt)
    set figure(numbering:"1",gap:4pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(font:face,size:11pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:11pt)
    show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
    if has(s("body")) {s("body")}
    if has(s("appendix")) {
      pagebreak(weak:true)
      let appendix-content=s("appendix")
      context {
        let h-before=counter(heading).get()
        let i-before=counter(figure.where(kind:image)).get()
        let t-before=counter(figure.where(kind:table)).get()
        let e-before=counter(math.equation).get()
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          // The journal requires numbered Appendix 1, 2; Chinese appendix figures use 附圖/附表
          // and English uses Figure A1/Table A1, continuously across the appendix material.
          let app-num(..ns)=if ns.pos().len()==1{
            (if en{"Appendix "}else{"附錄 "})+str(ns.pos().first())
          }else{numbering("1.1",..ns.pos())}
          set heading(numbering:app-num,supplement:if en{[Appendix]}else{[附錄]})
          show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[附圖]},numbering:if en{n=>"A"+str(n)}else{"1"})
          show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[附表]},numbering:if en{n=>"A"+str(n)}else{"1"})
          set math.equation(numbering:n=>"(A"+str(n)+")")
          let children=appendix-content.fields().at("children",default:(appendix-content,))
          if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){
            heading(numbering:none,if en{[Appendix 1]}else{[附錄 1]})
          }
          appendix-content
        }
        counter(heading).update(h-before)
        counter(figure.where(kind:image)).update(i-before)
        counter(figure.where(kind:table)).update(t-before)
        counter(math.equation).update(e-before)
      }
    }
    if has(s("notes")) {s("notes")}
    if has(s("figures")) {s("figures")}
    if has(s("tables")) {s("tables")}
    if entries.len()>0 or has(manual) {
      pagebreak(weak:true)
      row(if en{[References]}else{[參考文獻]},size:16pt,weight:"bold",pos:center,sticky:true,below:12pt)
      if has(manual){row(manual)}
      let order = if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
      let sorted(es)=if order.len()==0{es}else{es.sorted(key:e=>{
        let i=order.position(x=>x==e.key or x==e.id)
        if i==none{(1,e.order)}else{(0,i)}
      })}
      for es in (entries.filter(e=>e.lang=="zh"),entries.filter(e=>e.lang!="zh")){
        if es.len()>0 {
          oni-bib-default(mode:"hanging",entries:sorted(es),hanging-indent:2em,leading:6pt,entry-spacing:6pt)
        }
      }
    }
  }
  let translated-title = if en {m("title_zh")}else{m("title_en")}
  let translated-kw = if en {m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  let translated-abstract = if en{s("abstract-zh")}else{s("abstract-en")}
  if has(translated-title) or has(translated-kw) or has(translated-abstract) {
    pagebreak(weak:true)
    front(translated-title,translated-kw,trans:true)
  }
  if has(translated-abstract){
    pagebreak(weak:true)
    let f=if en{zh-serif}else{latin-serif}
    row(if en{oni-passage("zh-TW",[摘　要])}else{[Abstract]},f:f,size:16pt,weight:"bold",pos:center,above:12pt,below:18pt,sticky:true)
    row(if en{oni-passage("zh-TW",translated-abstract)}else{translated-abstract},f:f,indent:if en{2em}else{.35in})
  }
}
