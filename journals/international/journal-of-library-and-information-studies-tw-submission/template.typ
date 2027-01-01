#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let en=meta.lang_code=="en"
  let m(k)=meta.at(k,default:"")
  let local-extra=slots.at(if en{"abstract-en"}else{"abstract-zh"},default:none)
  let primary-abstract=slots.at("abstract",default:none)
  let both-local=primary-abstract not in (none,[],[ ],"") and local-extra not in (none,[],[ ],"") and primary-abstract!=local-extra
  let s(k)=if k=="abstract" and primary-abstract in (none,[],[ ],""){local-extra}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let named=not meta.is_blind
  let face=if en{latin-serif}else{zh-serif}
  let lead=if en{5pt}else{8pt}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(Continued)]}else{[（續）]};v(4pt)})},repeat-caption:true)
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:10pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.2in}else{2em},all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,f:face,size:10pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt,ld:lead)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:f,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let unit-index(i)=authors.slice(0,i+1).filter(a=>units(a).len()>0).len()
  let contact={
    if has(m("corresponding")){[通訊作者 Corresponding Author: #m("corresponding")];linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    for a in authors{if has(a.at("email",default:"")){[#a.name: #a.email];linebreak()}}
    if has(m("position")){m("position");linebreak()}
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("funding")){m("funding")}
  }
  let has-contact=named and authors.len()>0 and has(contact)
  let is-corr(i,a)=a.name==m("corresponding") or (not has(m("corresponding")) and i==0)
  row(meta.title,f:if en{latin-serif}else{zh-strong},size:if en{16pt}else{18pt},weight:if en{"regular"}else{"bold"},pos:center,above:10pt,below:14pt,sticky:true)
  if not en and has(m("title_en")){row(m("title_en"),f:latin-serif,size:16pt,pos:center,above:0pt,below:10pt,sticky:true,ld:5pt)}
  if authors.len()>0{
    let names={
      for (i,a) in authors.enumerate(){
        if i>0{if en{[, ]}else{[　]}}
        let us=units(a)
        a.name
        if us.len()>0{
          footnote(numbering:n=>str(unit-index(i)),{
            for u in us{
              u.name
              if has(u.at("name_en",default:"")){linebreak();text(font:latin-serif,u.name_en)}
              linebreak()
            }
          })
        }
        if has-contact and is-corr(i,a){footnote(numbering:n=>"*",contact)}
      }
      if has-contact and has(m("corresponding")) and not authors.any(a=>a.name==m("corresponding")){footnote(numbering:n=>"*",contact)}
    }
    row(names,f:if en{latin-sans}else{zh-strong},size:12pt,weight:"bold",pos:center,above:6pt,below:6pt,sticky:true)
    if not en{
      let names-en={
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          let n=a.at("name_en",default:"")
          if has(n){n}else{a.name}
          if units(a).len()>0{super(str(unit-index(i)))}
          if has-contact and is-corr(i,a){super("*")}
        }
      }
      row(names-en,f:latin-sans,size:12pt,weight:"bold",pos:center,above:0pt,below:8pt,sticky:true,ld:5pt)
    }
  }
  if has(s("abstract")){
    row(if en{[Abstract]}else{[摘　要]},f:face,size:12pt,weight:"bold",pos:center,sticky:true,above:10pt)
    row(s("abstract"),indent:if en{.2in}else{2em},ld:lead)
    if both-local{row(local-extra,indent:if en{.2in}else{2em},ld:lead)}
  }
  if meta.keywords_list.len()>0{row([#if en{[Keywords: ]}else{[關鍵字：]}#meta.keywords_list.join(if en{"; "}else{"、"})])}
  if not en{
    if has(s("abstract-en")){
      row([Abstract],f:latin-serif,size:12pt,weight:"bold",pos:center,sticky:true,above:12pt,ld:5pt)
      row(s("abstract-en"),f:latin-serif,size:10pt,indent:.2in,ld:5pt)
    }
    if meta.keywords_en_list.len()>0{row([Keywords: #meta.keywords_en_list.join("; ")],f:latin-serif,ld:5pt)}
  }
  let all=s("bib_entries")
  let entries=if all==none{()}else{all}
  let manual=s("bib_manual")
  let body-present=has(s("body")) or has(s("extended-abstract")) or has(s("appendix")) or has(s("notes")) or entries.len()>0 or has(manual) or has(s("figures")) or has(s("tables")) or has(s("ai-disclosure")) or (named and has(s("acknowledgements")))
  if body-present{
    pagebreak(weak:true)
    set page(columns:2)
    counter(footnote).update(0)
    set columns(gutter:12pt)
    let chinese-number(..v)={
      let n=v.pos()
      let p=("壹、","一、","（一）","1.","（1）")
      if n.len()==1 and n.last()<=10{("壹","貳","參","肆","伍","陸","柒","捌","玖","拾").at(n.last() - 1)+"、"}else{str(numbering(p.at(calc.min(n.len() - 1,4)),n.last())).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")}
    }
    set heading(numbering:if en{"1."}else{chinese-number})
    show heading:set text(font:if en{latin-serif}else{zh-strong},size:11pt,weight:"bold")
    show heading.where(level:1):set text(font:face,size:14pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:10pt,below:10pt,sticky:true)
    set figure(numbering:if en{"1"}else{"一"},gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
    set figure.caption(position:top,separator:if en{[. ]}else{h(.5em)})
    show figure.caption:c=>block(width:100%,sticky:true,{
      set text(font:if en{latin-serif}else{zh-strong},size:11pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,c)
      v(4pt)
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
    if has(s("extended-abstract")){
      {
        set text(font:latin-serif,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
        set par(first-line-indent:(amount:.2in,all:true),leading:5pt,spacing:5pt,justify:true)
        set heading(numbering:"1.")
        row([Extended Abstract],f:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true,ld:5pt)
        s("extended-abstract")
      }
      if has(s("body")){pagebreak(weak:true);counter(heading).update(0)}
    }
    if has(s("body")){s("body")}
    if has(s("appendix")){ context {
      let saved-headings = counter(heading).get()
      let saved-images = counter(figure.where(kind: image)).get().first()
      let saved-tables = counter(figure.where(kind: table)).get().first()
      let saved-equations = counter(math.equation).get().first()
      let app-label = if en { [Appendix] } else { [附錄] }
      let app = s("appendix")
      let app-number(..args) = {
        let ns = args.pos()
        if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
      }
      let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
      set heading(numbering: app-number, supplement: app-label)
      counter(heading).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      show heading.where(level: 1): h => {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        h
      }
      show figure.where(kind: image): set figure(numbering: app-item-number)
      show figure.where(kind: table): set figure(numbering: app-item-number)
      show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
      let children = app.at("children", default: (app,))
      if not children.any(h => h.func() == heading and h.depth == 1) {
        heading(numbering: none, [#app-label A])
        counter(heading).update(1)
      }
      app
      counter(figure.where(kind: image)).update(saved-images)
      counter(figure.where(kind: table)).update(saved-tables)
      counter(math.equation).update(saved-equations)
      counter(heading).update(saved-headings)
    } }
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    if has(s("notes")){s("notes")}
    if has(s("ai-disclosure")){
      row(if en{[AI Use Disclosure]}else{[AI 使用聲明]},size:12pt,weight:"bold",sticky:true)
      s("ai-disclosure")
    }
    if named and has(s("acknowledgements")){
      row(if en{[Acknowledgments]}else{[誌謝]},size:12pt,weight:"bold",sticky:true)
      s("acknowledgements")
    }
    if entries.len()>0 or has(manual){
      row(if en{[References]}else{[參考書目 References]},f:if en{latin-serif}else{zh-strong},size:14pt,weight:"bold",sticky:true)
      if has(manual){row(manual)}
      let order=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
      let sorted(es)=if order.len()==0{es}else{es.sorted(key:e=>{
        let idx=order.position(x=>x==e.key or x==e.id)
        if idx==none{(1,e.order)}else{(0,idx)}
      })}
      for es in (entries.filter(e=>e.lang=="zh"),entries.filter(e=>e.lang!="zh")){
        if es.len()>0{oni-bib-default(mode:"hanging",entries:sorted(es),hanging-indent:2em,leading:lead,entry-spacing:lead)}
      }
    }
  }
  if en and (has(m("title_zh")) or has(s("abstract-zh")) or has(m("keywords_zh"))){
    pagebreak(weak:true)
    set page(columns:1)
    row(oni-passage("zh-TW",m("title_zh")),f:zh-strong,size:18pt,weight:"bold",pos:center,above:10pt,below:14pt,sticky:true)
    if has(s("abstract-zh")){
      row(oni-passage("zh-TW",[摘　要]),f:zh-serif,size:12pt,weight:"bold",pos:center,sticky:true)
      row(oni-passage("zh-TW",s("abstract-zh")),f:zh-serif,indent:2em,ld:8pt)
    }
    if has(m("keywords_zh")){row(oni-passage("zh-TW",[關鍵字：#m("keywords_zh")]),f:zh-serif,ld:8pt)}
  }
}
