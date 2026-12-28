#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let records=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(u=>has(get(u,"name")))
 let keys=records.map(u=>u.name).dedup()
 let explicit=val("corresponding_author")
 let marked=authors.filter(a=>a.at("corresponding",default:false)==true)
 let contact=if has(explicit) {authors.find(a=>a.name==explicit)}else if marked.len()==1 {marked.first()}else{none}
 let print-name(s,english:false)=if not english and s.match(regex("^\\p{Han}{2}$"))!=none {let a=s.clusters();[#a.first()#h(1em)#a.last()]}else{s}
 let en(k)={let r=records.find(u=>u.name==k and has(get(u,"name_en")));if r!=none {r.name_en}}
 let txt(s,c,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt,centered:false)=block(width:100%,above:above,below:below,breakable:true,if centered {align(center,c)}else{c})
 let byline(english:false)={
   let p=if english {"name_en"}else{"name"}
   let aa=authors.filter(a=>has(get(a,p)))
   let names=aa.map(a=>{
     let unit=a.at("affiliation_list",default:()).map(u=>u.name).dedup().filter(k=>k in keys and (not english or en(k)!=none))
     let marks=unit.map(k=>str(keys.position(u=>u==k)+1))
     let sign=(if keys.len()>1 {marks.join(",")}else{""})+(if contact!=none and a==contact {"*"}else{""})
     [#print-name(a.at(p),english:english)#if sign!="" {super(sign)}]
   })
   if names.len()>0 {
     line(txt(12pt,names.join(if english {", "}else{"，"}),f:if english {latin-serif}else{zh-serif}),below:6pt,centered:true)
     let refs=keys.enumerate().filter(((_,k))=>not english or en(k)!=none).map(((i,k))=>[#if keys.len()>1 {[#(i+1). ]}#if english {en(k)}else{k}])
     if refs.len()>0 {line(txt(12pt,if english {[(#refs.join(linebreak()))]}else{[（#refs.join("；")）]},f:if english {latin-serif}else{zh-serif}),below:6pt,centered:true)}
   }
 }
 let optional(k,x)=if has(x) {line([#strong(k)#x])}
 let front-notes=(("作者简介：","first_author_bio"),("*通信作者：","corresponding_details"),("基金项目：","funding"))
 let note-lines=front-notes.filter(((_,k))=>has(val(k))).map(((t,k))=>[#strong(t)#val(k)])
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set heading(numbering:"1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   let first=query(heading).at(0,default:none)
   let intro=d==1 and first!=none and first.location()==hd.location() and hd.body in ([引言],[引 言],[前言],[前 言])
   if intro {counter(heading).update(0)}
   set par(first-line-indent:0pt)
   block(sticky:true,above:10pt,below:6pt,txt(if d==1 {13pt}else if d==2 {12pt}else{11pt},[#if not intro and hd.numbering!=none {counter(heading).display(hd.numbering);h(.65em)}#hd.body],f:zh-serif,w:"bold"))
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show footnote.entry:n=>if n.note.numbering!=none and numbering(n.note.numbering,1)==[] {n.note.body}else{n}
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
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
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt)
   line(txt(18pt,meta.title,f:zh-serif,w:"bold"),below:10pt,centered:true)
   if named and note-lines.len()>0 {
     block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],note-lines.join(linebreak())))
     counter(footnote).update(0)
   }
   if named {byline()}
   optional("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(16pt,val("title_en"),f:latin-serif,w:"bold"),above:12pt,below:9pt,centered:true)}
     if named {byline(english:true)}
     optional("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {optional("Key words: ",meta.keywords_en_list.join("; "))}
   }
   if has(val("classification_code")) or has(val("article_code")) {
     line(txt(10.5pt,[#if has(val("classification_code")) {strong[中图分类号：];val("classification_code")}#if has(val("classification_code")) and has(val("article_code")) {h(1.25em)}#if has(val("article_code")) {strong[文献标志码：];val("article_code")}]))
   }
 }
 v(10pt)
 slots.body
 if named and "acknowledgements" in slots {line(strong[致谢],above:10pt);slots.acknowledgements}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {line(strong[参考文献：],above:10pt);({render-bib(slots.at("bib_manual", default: none), leading:6pt, entry-spacing:6pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}})}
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
