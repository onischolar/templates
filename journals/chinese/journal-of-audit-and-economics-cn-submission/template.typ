#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:false,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let ns=au.map(a=>get(a,k)).filter(has)
   if ns.len()>0 {centerline(tx(11pt,ns.join(if english {", "}else{"，"}),font:if english {latin-serif}else{zh-serif}),below:5pt)}
 }
 let summary-text(english:false)=slots.at(if english {"abstract-en"}else{"abstract"},default:none)
 let units(english:false)=au.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>get(u,if english {"name_en"}else{"name"})).filter(has).dedup().join(if english {"; "}else{"；"})
 let row(k,v,english:false,size:10.5pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:15pt - size,spacing:15pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt)
 set heading(numbering:(..nn)=>{
   let n=nn.pos()
   if n.len()==1 {numbering("一、",n.last())}
   else if n.len()==2 {numbering("（一）",n.last())}
   else if n.len()==3 {numbering("1.",n.last())}
   else {numbering("（1）",n.last())}
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {9pt}else{5pt},below:4.5pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d<=2 {zh-sans}else{zh-serif}))
 }
 set footnote(numbering:"①")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 set table(stroke: (_,y)=>if y==0{(top:.75pt,bottom:.45pt)})
 show table:it=>block(breakable:true,stroke:(bottom:.75pt),it)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(1em))
 show figure.caption:set align(center)
 show figure.where(kind:table):set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 // The toolkit's default keeps tables that fit one page atomic. An inline
 // manuscript instead paginates native rows in the available space.
 show figure.where(kind:table):f=>{
   if f.caption!=none {block(width:100%,sticky:true,below:f.gap,align(center,f.caption))}
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(12pt,k,font:zh-sans))
 let part=meta.at("document_part",default:"main")
 let sk(k)=slots.at(k,default:none)
 let safe(k)=if named {k}else{k+"-blind"}
 let extra(k,lab)=if has(sk(k)){section(lab);sk(k)}
 let author-page()={
   set par(first-line-indent:0pt)
   centerline(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:7pt)
   if has(val("subtitle")){centerline(tx(13pt,val("subtitle")),below:6pt)}
   if has(val("title_en")){centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),below:6pt)}
   section[作者信息]
   if named{
     for a in au{
       row([作者：],get(a,"name"))
       row([英文姓名：],get(a,"name_en"))
       let units=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(has)
       if units.len()>0{row([单位：],units.join("；"))}
       for (lab,k) in (("单位英文名","affiliation_en"),("部门","department"),("职称","position"),("学位","degree"),("出生年月","birth_date"),("性别","gender"),("籍贯","birthplace"),("民族","ethnicity"),("职务","role"),("邮政编码","postcode"),("研究方向","research_direction"),("现址","present_address"),("附注","note"),("通信地址","address"),("所在城市","location"),("联系电话","phone"),("电子邮箱","email"),("ORCID","orcid")){
         row([#lab：],get(a,k))
       }
     }
     row([作者简介：],val("author_bio"))
     row([联系方式：],val("contact"))
     if part=="author-page"{row([基金项目：],val("funding"))}
     extra("biography",[作者简介])
   }
   row([字数：],val("word_count"))
   if part=="author-page"{extra(safe("acknowledgements"),[致谢]);extra(safe("author-contributions"),[作者贡献]);extra(safe("conflicts"),[利益冲突声明]);extra(safe("data-availability"),[数据可用性声明])}
 }
 if part=="author-page"{author-page();return}
 if part=="supplement"{centerline(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:7pt);section[补充材料];sk("supplement");return}

 {
   set par(first-line-indent:0pt)
   centerline(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:7pt)
   if has(val("subtitle")) {centerline(tx(13pt,val("subtitle")),below:6pt)}
   byline()
   if has(units()) {centerline(tx(9pt,[(#units())]),below:6pt)}
   if named and has(val("funding")) {
     block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{row([基金项目：],val("funding"),size:9pt,below:0pt)}))
     counter(footnote).update(0)
   }
   row([摘要：],summary-text())
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:6pt)}
   if has(val("title_en")) or has(summary-text(english:true)) or meta.keywords_en_list.len()>0 {
     byline(english:true)
     if has(units(english:true)) {centerline(tx(9pt,[(#units(english:true))],font:latin-serif),below:6pt)}
   }
   row([Abstract: ],summary-text(english:true),english:true)
   if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "),english:true)}
 }
 slots.body
 sk("tables");sk("figures")
 extra("notes",[附注])
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if not named{extra("acknowledgements-blind",[致谢])}
 extra(safe("author-contributions"),[作者贡献])
 extra(safe("conflicts"),[利益冲突声明])
 extra(safe("data-availability"),[数据可用性声明])
 extra(safe("ai-declaration"),[人工智能使用说明])
 if slots.bib_entries.len()>0 or slots.bibliography not in (none,[],[ ]) {
   section[参考文献]
   show "et al.":v=>emph(v)
   let manual=slots.at("bib_manual",default:none)
   if manual not in (none,[],[ ]) {render-bib(manual,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)}
   if slots.bib_entries.len()>0 {oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)}
 }
 if "appendix" in slots {
   let app-label = [附录]
   let app = slots.appendix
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
 }
 if has(sk("supplement")){extra("supplement",[补充材料])}
 if part=="complete"{pagebreak(weak:true);author-page()}
}
