#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:9pt,spacing:9pt);set text(size:9pt,top-edge:9pt,bottom-edge:0pt);[#txt(k,s:9pt,f:zh-sans)#v]})}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:57pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
 let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
 let unit-names=units.map(u=>get(u,"name")).filter(has).dedup()
 let indices(a)=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(k=>k in unit-names).dedup().map(k=>unit-names.position(x=>x==k)+1)
 let tag(i)=str(i)
 let mark(a)=if unit-names.len()>1 and indices(a).len()>0 {super(indices(a).map(tag).join(","))}
 let selected=authors.find(a=>a.at("corresponding",default:false))
 if selected==none {selected=authors.at(0,default:none)}
 let bio=if named {val("author_biography")}else{none}
 let is-star(a)=has(bio) and selected!=none and a==selected
 let author-en=authors.filter(a=>has(get(a,"name_en")))
 let units-cn=unit-names.enumerate().map(((i,n))=>if unit-names.len()>1 {[#tag(i + 1).#n]}else{n})
 let units-eng=unit-names.enumerate().map(((i,n))=>{
    let e=units.filter(u=>get(u,"name")==n).map(u=>get(u,"name_en")).filter(has).at(0,default:none)
    if not has(e) {none}else if unit-names.len()>1 {[#tag(i + 1).#e]}else{e}
 }).filter(has)
 let notes=if named {(("收稿日期：",val("received_date")),("基金项目：",val("funding")),("*作者简介：",bio)).filter(pair=>has(pair.last())).map(((k,v))=>[#k#v])}else{()}
 let pn(n)=n.at("numbering",default:none)!=none and numbering(n.numbering,1)==[]
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt)
 show footnote.entry:n=>if pn(n.note) {n.note.body}else{n}
 set heading(numbering:"1.1")
 show heading:hd=>context {
   set par(first-line-indent:0pt)
   block(sticky:true,above:11pt,below:6pt,txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.7em)}#hd.body],s:14pt,f:zh-sans))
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
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 show figure.caption:set text(size:10.5pt,font:zh-serif,top-edge:10.5pt,bottom-edge:0pt)
 show table:set text(size:10.5pt,font:zh-serif,top-edge:10.5pt,bottom-edge:0pt)
 let doi=val("doi")
 let class-id=val("classification")
 let doc-code=val("document_code")
 let code(k,v,en:false)=if has(v) {if en {[#k#v]}else{[#txt(k,s:9pt,f:zh-sans)#v]}}
 {
   set par(first-line-indent:0pt,justify:false,leading:9.2pt,spacing:9.2pt)
   line(txt([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(n=>calc.max(0,n - 1))}],s:22pt),below:9pt,centered:true)
   if has(val("subtitle")) {line(txt([——#val("subtitle")],s:22pt),below:9pt,centered:true)}
   if authors.len()>0 {
     line(txt(authors.map(a=>[#a.name#mark(a)#if is-star(a) {super([\*])}]).join("，"),s:16pt),below:10pt,centered:true)
     if unit-names.len()>0 {line(txt([（#units-cn.join("；")）],s:16pt),below:9pt,centered:true)}
   }
   row("[摘 要]",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("[关键词]",meta.keywords_list.join("　"))}
   let cn=(code("[中图分类号] ",class-id),code("[文献标识码] ",doc-code),code("[DOI] ",doi)).filter(has)
   if cn.len()>0 {line(txt(cn.join(h(2.5em)),s:9pt),above:3.3pt)}
 }
 {
   set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
   set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
   if has(val("title_en")) {line(txt(val("title_en"),s:16pt,f:latin-serif),above:12pt,below:7.5pt,centered:true)}
   if has(val("subtitle_en")) {line(txt(val("subtitle_en"),s:16pt,f:latin-serif),below:7.5pt,centered:true)}
   if author-en.len()>0 {line(author-en.map(a=>[#a.name_en#mark(a)]).join(", "),below:7.5pt,centered:true)}
   if units-eng.len()>0 {line([(#units-eng.join("; "))],below:7.5pt,centered:true)}
   let ae=slots.at("abstract-en",default:none)
   if has(ae) {line([Abstract: #ae])}
   if meta.keywords_en_list.len()>0 {line([Keywords: #meta.keywords_en_list.join("; ")])}
   let en=(code("CLC Numbers: ",class-id,en:true),code("Document Code: ",doc-code,en:true),code("DOI: ",doi,en:true)).filter(has)
   if en.len()>0 {line(en.join(h(2em)))}
 }
 pagebreak(weak:true)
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
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   set par(first-line-indent:0pt,justify:false,leading:7.5pt,spacing:7.5pt)
   line(txt([参考文献],s:14pt,f:zh-sans),above:11pt,below:6pt,sticky:true)
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries)
 }
}
