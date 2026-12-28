#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89/%E7%BB%BC%E5%90%88%E6%80%A7%E6%9C%9F%E5%88%8A%E6%96%87%E7%8C%AE%E5%BC%95%E8%AF%81%E6%8A%80%E6%9C%AF%E8%A7%84%E8%8C%83%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%89.csl")
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let records=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(u=>has(get(u,"name")))
 let keys=records.map(u=>u.name).dedup()
 let txt(s,c,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt,centered:false)=block(width:100%,above:above,below:below,breakable:true,if centered {align(center,c)}else{c})
 let optional(k,x)=if has(x) {line([#strong(k)#x])}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
 set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true),justify:true)
 set heading(numbering:(..ns)=>{
   let levels=ns.pos()
   let k=levels.last()
   if levels.len()==1 {numbering("一、",k)}
   else if levels.len()==2 {numbering("（一）",k)}
   else if levels.len()==3 {numbering("1.",k)}
   else {numbering("（1）",k)}
 })
 show heading:hd=>context {
   set par(first-line-indent:0pt)
   block(sticky:true,above:10pt,below:6pt,txt(12pt,[#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.65em)}#hd.body],w:"bold"))
 }
 let funding-number=_=>[]
 set footnote.entry(separator:none,indent:0pt,gap:0pt)
 show footnote.entry:it=>if it.note.numbering==funding-number {
   block(width:100%,above:4pt,breakable:true)[#std.line(length:25%,stroke:.4pt)#v(3pt)#txt(10pt,it.note.body)]
 }
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let head=t.children.at(0,default:none)
   if head!=none and head.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt)
   line(txt(18pt,meta.title,w:"bold"),below:8pt,centered:true)
   if named and authors.len()>0 {
     let names=authors.map(a=>{
       let ids=a.at("affiliation_list",default:()).map(u=>u.name).dedup().filter(u=>u in keys).map(k=>str(keys.position(u=>u==k)+1))
       [#a.name#if keys.len()>1 and ids.len()>0 {super(ids.join(","))}]
     })
     line(txt(11pt,names.join("，")),below:6pt,centered:true)
     if keys.len()>0 {
       let us=keys.enumerate().map(((n,u))=>[#if keys.len()>1 {[#str(n+1). ]}#u])
       line(txt(10.5pt,[（#us.join("；")）]),below:6pt,centered:true)
     }
   }
   optional("内容摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
   if named and has(val("funding")) {footnote(numbering:funding-number,[#strong[基金项目：]#val("funding")])}
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(14pt,val("title_en"),f:latin-serif,w:"bold"),above:8pt,below:6pt,centered:true)}
     optional("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {optional("Keywords: ",meta.keywords_en_list.join("; "))}
   }
 }
 v(10pt)
 {
   show footnote:n=>context {
     let i=query(selector(<mc-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=not other-style and b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<mc-authored-note>#super(link(label("mc-note-"+str(i)),numbering("①",i)))]
   }
   slots.body
   if "appendix" in slots {
    let appendix-content = slots.appendix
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
 }
 context {
   let records=query(<mc-authored-note>)
   if records.len()>0 {
     block(sticky:true,above:12pt,strong[注释])
     set par(first-line-indent:0pt,justify:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if not other-style and target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),numbering("①",i+1))#h(.5em)#r.value.body]#label("mc-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
 if named {
   set par(first-line-indent:0pt)
   if has(val("author_positions")) [#line([#strong[作者职务职称：]#val("author_positions")],above:10pt)]
   optional("通信地址：",val("correspondence_address"))
   optional("邮政编码：",val("postal_code"))
   optional("联系电话：",val("contact_phone"))
   optional("电子邮箱：",val("contact_email"))
 }
}
