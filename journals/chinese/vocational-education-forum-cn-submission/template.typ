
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

 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt);set text(size:9pt,top-edge:9pt,bottom-edge:0pt);[#txt(k,s:10.5pt,f:zh-sans)#v]})}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
 let section(c)=line(txt(c,s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
 set footnote.entry(separator:none)
 show footnote.entry: _ => none
 set heading(numbering:(..xs)=>{
   let c=xs.pos()
   let n=c.last()
   if c.len()==1 {[#numbering("一",n)、]} else if c.len()==2 {[（#numbering("一",n)）]} else if c.len()==3 {[#n.]} else {[（#n）]}
 })
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {10pt}else{6pt},below:4pt,txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.55em)}#hd.body],s:if d==1 {13pt}else{10.5pt},f:if d <= 2 {zh-sans}else{zh-serif}))
 }
 set table(stroke:none,inset:(x:4pt,y:2.5pt))
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let h0=t.children.at(0,default:none)
   if h0!=none and h0.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
     table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h0.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
    if t!=none and t.children.len()<=1+t.columns.len()*3{f}else{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        show block:set block(breakable:true)
        f.body
      })
    }
  }
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.caption:set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
 show table:set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(meta.title,s:18pt,f:zh-sans,w:"bold"),below:7pt,centered:true,sticky:true)
   if has(val("subtitle")) {line(txt([——#val("subtitle")],s:14pt),below:6pt,centered:true)}
   if authors.len()>0 {line(txt(authors.map(a=>a.name).join("，"),s:11pt),below:6pt,centered:true)}
   row("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("关键词：",meta.keywords_list.join("；"))}
 }

 if named {
   row("基金项目：",val("funding"))
   row("作者简介：",val("author_biography"))
 }
 v(8pt)
 {
   show footnote:n=>context {
     let i=query(selector(<vocational-education-forum-authored-note>).before(here(),inclusive:false)).len()+1
     let b=n.body
     let cited=b.func()==link and repr(b.dest).starts-with("<oni-ref-")
     let actual=(body:b,source:if cited {b.dest})
     [#metadata(actual)<vocational-education-forum-authored-note>#super(link(label("vocational-education-forum-note-"+str(i)),numbering("①",i)))]
   }
   slots.body
   if "acknowledgements" in slots and named {line(txt([致谢],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true);slots.acknowledgements}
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
   let records=query(<vocational-education-forum-authored-note>)
   if records.len()>0 {
     set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
     set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
     line(txt([注释],s:12pt,f:zh-sans),above:9pt,below:5pt,sticky:true)
     let seen=()
     for (i,r) in records.enumerate() {
       let target=r.value.source
       [#block(width:100%,breakable:true)[#if target!=none and target not in seen {[#metadata(none)#target]}#link(r.location(),numbering("①",i+1))#h(.5em)#r.value.body]#label("vocational-education-forum-note-"+str(i+1))]
       if target!=none {seen.push(target)}
     }
   }
 }
 if slots.bibliography not in (none,[],[ ]) {
   set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   line(txt([参考文献],s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
   {
     slots.at("bib_manual", default: none)
     if slots.bib_entries.len()>0 {
       oni-bib-default(mode:"hanging",entries:slots.bib_entries)
     }
   }
 }

 {
   let en-title=val("title_en")
   let ae=slots.at("abstract-en",default:none)
   set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
   set text(font:latin-serif,size:10.5pt,lang:"en",top-edge:10.5pt,bottom-edge:0pt)
   if has(en-title) {line(txt(en-title,s:14pt,f:latin-serif,w:"bold"),above:9pt,below:5pt,sticky:true)}
   if has(ae) {line([#strong[Abstract: ]#ae])}
   if meta.keywords_en_list.len()>0 {line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],above:3pt,below:3pt)}
 }
 if named {
   row("通讯地址：",val("postal_address"))
   row("邮政编码：",val("postal_code"))
   row("联系电话：",val("phone"))
   row("电子邮箱：",val("email"))
 }
}
