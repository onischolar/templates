#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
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
 show footnote.entry:_=>[]
 set footnote.entry(separator:none)
 set table(stroke:.45pt,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 if named and (authors.len()>0 or ("correspondence_address", "postal_code", "contact_phone", "contact_email").any(k => has(val(k))) or has(slots.at("acknowledgements",default:none))) {
   {
     set par(first-line-indent:0pt)
     line(txt(18pt,meta.title,w:"bold"),below:18pt,centered:true)
     optional("作者：",authors.map(a=>a.name).join("，"))
     if keys.len()>0 {optional("工作单位：",keys.join("；"))}
     optional("作者简介：",val("author_biography"))
     optional("基金项目：",val("funding"))
     optional("致谢：",slots.at("acknowledgements",default:none))
     optional("通讯地址：",val("correspondence_address"))
     optional("邮政编码：",val("postal_code"))
     optional("联系电话：",val("contact_phone"))
     optional("邮箱：",val("contact_email"))
   }
   pagebreak(weak:true)
 }
 {
   set par(first-line-indent:0pt)
   line(txt(18pt,meta.title,w:"bold"),below:8pt,centered:true)
   if has(val("title_en")) {line(txt(14pt,val("title_en"),f:latin-serif,w:"bold"),below:10pt,centered:true)}
   optional("内容提要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
 }
 v(10pt)
 {
   show footnote:n=>context {
     let i=query(selector(<lx-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=not other-style and b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<lx-authored-note>#super(link(label("lx-note-"+str(i)),numbering("①",i)))]
   }
   slots.body
   if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
 }
 context {
   let records=query(<lx-authored-note>)
   if records.len()>0 {
     line(strong[注释],above:12pt)
     set par(first-line-indent:0pt,justify:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if not other-style and target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),numbering("①",i+1))#h(.5em)#r.value.body]#label("lx-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
  let manual-bib=slots.at("bib_manual",default:none)
  if other-style and (manual-bib not in (none,[],[ ],"") or slots.bib_entries.len()>0) {
    parbreak()
    slots.at("bibliography",default:none)
  } else if not other-style and manual-bib not in (none,[],[ ],"") {
    let lang=meta.at("lang",default:"zh-CN")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant"){[本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。]}
      else if meta.at("lang_code",default:"zh")=="zh"{[本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。]}
      else{[This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.]}
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
}
