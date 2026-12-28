#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let people=if named {meta.authors}else{()}
 let val(o,k)={let v=o.at(k,default:"");if v==none {""}else{v}}
 let get(k)=val(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(val(u,"name")))
 let all=people.map(aff).flatten()
 let units=all.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let idx(s)=units.position(u=>u==s)+1
 let eng(s)={let u=all.find(x=>x.name==s and has(val(x,"name_en")));if u==none {""}else{u.name_en}}
 let tx(s,body,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,body)
 let ctr(body,above:0pt,below:0pt)=block(width:100%,above:above,below:below,sticky:true,align(center,body))
 let field(label,body)=if has(body) {block(above:0pt,below:0pt,breakable:true)[#strong(label)#body]}
 let info(label,body)=if has(body) {block(inset:(left:53.52pt),breakable:true,above:0pt,below:0pt,{
   set par(first-line-indent:0pt)
   [#h(-53.52pt)#strong(label)#body]
 })}
 let front(en-mode:false)={
   let k=if en-mode {"name_en"}else{"name"}
   let current=people.filter(a=>has(val(a,k)))
   let f=if en-mode {latin-serif}else{zh-serif}
   if current.len()>0 {
     let names=current.map(a=>{
       let ids=own(a).filter(u=>not en-mode or eng(u)!="").map(u=>str(idx(u)))
       [#val(a,k)#if ids.len()>0 {super(size:.65em,typographic:false,ids.join(","))}]
     })
     ctr(tx(10.5pt,names.join(if en-mode {", "}else{"，"}),font:f),below:3.8pt)
     let active=current.map(own).flatten().dedup()
     let rows=units.filter(u=>u in active and (not en-mode or eng(u)!="")).map(u=>if en-mode {[#idx(u). #eng(u)]}else{[#idx(u). #u]})
     if rows.len()>0 {ctr(tx(10.5pt,if en-mode {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:f),below:5pt)}
   }
 }
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:(x:54pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21.36pt,all:true),leading:3.8pt,spacing:3.8pt)
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set heading(numbering:"1.1")
 show heading:it=>context {
   let d=it.at("depth",default:1)
   let first=query(heading).at(0,default:none)
   let intro=d==1 and first!=none and first.location()==it.location() and it.body in ([引言],[引 言])
   if intro {counter(heading).update(0)}
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {8pt}else{5pt},below:if d==1 {15.66pt}else{7.26pt},tx(if d==1 {15pt}else if d==2 {14pt}else{10.5pt},[#if it.numbering!=none {if intro {[0]}else{counter(heading).display(it.numbering)};h(.5em)}#it.body],font:zh-sans,weight:"bold"))
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
 show table:t=>{
   let hd=t.children.at(0,default:none)
   if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
     table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>block(width:100%,breakable:true,{
   if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
   show block:set block(breakable:true)
   f.body
 })
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:5.28pt,spacing:5.28pt)
 let part(x)=block(sticky:true,above:8pt,below:5pt,tx(15pt,x,font:zh-sans,weight:"bold"))
 {
   set par(first-line-indent:0pt)
   if named {
     info([基金项目：],get("funding"))
     if has(get("author_biography")) {info([作者简介：],get("author_biography"))} else {info([作者简介：],slots.at("biography",default:none))}
     info([通讯作者：],get("corresponding_author"))
   }
   ctr(tx(22pt,meta.title,font:zh-sans,weight:"bold"),above:6pt,below:7pt)
   if has(get("subtitle")) {ctr(tx(12pt,get("subtitle")),below:5pt)}
   front()
   block(width:100%,inset:(x:10.68pt),breakable:true,{
     field([摘　要：],slots.at("abstract",default:none))
     if meta.keywords_list.len()>0 {
       if "abstract" in slots {v(6pt)}
       field([关键词：],meta.keywords_list.join("；"))
     }
     if named {field([开放科学（资源服务）标识码（OSID）：],get("osid"))}
     if has(get("classification_code")) or has(get("document_code")) {
       block[#if has(get("classification_code")) {[#strong[中图分类号：]#get("classification_code")]}#if has(get("classification_code")) and has(get("document_code")) {h(1.5em)}#if has(get("document_code")) {[#strong[文献标识码：]#get("document_code")]}]
     }
   })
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
 if named and "acknowledgements" in slots {part[致谢];slots.acknowledgements}
 if slots.bibliography not in (none,[],[ ]) {
   part[参考文献]
   set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.8pt,entry-spacing:3.8pt)}}
 }
 if has(get("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
   set par(first-line-indent:(amount:21.36pt,all:true),leading:3.8pt,spacing:3.8pt)
   set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   if has(get("title_en")) {ctr(tx(15pt,get("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:5pt)}
   front(en-mode:true)
   field([Abstract: ],slots.at("abstract-en",default:none))
   if meta.keywords_en_list.len()>0 {field([Key words: ],meta.keywords_en_list.join("; "))}
 }
}
