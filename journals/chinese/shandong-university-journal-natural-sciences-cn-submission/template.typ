#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 let a=if meta.is_blind {()}else{meta.authors}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let fs(body,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,body)
 let pane(c,centered:false,above:0pt,below:0pt,sticky:false)=block(width:100%,breakable:true,sticky:sticky,above:above,below:below,if centered{align(center,c)}else{c})
 let units=a.map(u=>u.at("affiliation_list",default:())).flatten()
 let keys=units.map(u=>get(u,"name")).filter(has).dedup()
 let idx(u,english:false)=u.at("affiliation_list",default:()).map(q=>get(q,"name")).filter(k=>k in keys and (not english or units.any(q=>q.name==k and has(get(q,"name_en"))))).dedup().map(k=>keys.position(x=>x==k)+1)
 let nmark(u,english:false)={
  let seq=idx(u,english:english)
  if keys.len()>1 and seq.len()>0 {super(seq.map(str).join(","))}
 }
 let cn=a.map(u=>[#u.name#nmark(u)]).join("，")
 let en=a.filter(u=>has(get(u,"name_en"))).map(u=>[#u.name_en#nmark(u,english:true)]).join(", ")
 let affiliations(eng:false)=keys.enumerate().map(((i,k))=>{
   let txt=if eng {units.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)}else{k}
   if has(txt) {if keys.len()>1 {[#(i+1). #txt]}else{txt}}
 }).filter(has).join(if eng {"; "}else{"；"})
 let some(k,label)=if has(val(k)){[#label#val(k)]}
 let private-notes=if meta.is_blind {()}else{(
 some("received_date",[收稿日期：]),some("first_author_biography",[作者简介：]),some("funding",[基金项目：])
 ).filter(has)}
 show:oni-academic-defaults
 set document(title:meta.title,author:a.map(u=>u.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:3.5pt,spacing:3.5pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set footnote(numbering:"①")
 set heading(numbering:"1.1.1")
 show heading:h0=>context {
  let d=h0.at("depth",default:1)
  pane(fs([#if h0.numbering!=none {counter(heading).display(h0.numbering);h(1em)}#h0.body],s:if d==1 {12pt}else{10.5pt},f:zh-serif),above:2.5pt,below:2.5pt,sticky:true)
 }
 set table(stroke:none,inset:(x:3.5pt,y:2.5pt))
 show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
 show table:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(k=>k.func()==table.hline or k.func()==table.vline) {
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(1em))
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
 show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
 show figure.caption.where(position:top):set block(sticky:true)
 set math.equation(numbering:"(1)",supplement:[式],number-align:end)
 let row(label,b,indent:false,sticky:false)=if has(b) {pane([#if indent {h(2em)}#label#b],below:3pt,sticky:sticky)}
 {
  set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  pane(fs([#meta.title#if private-notes.len()>0 {footnote(numbering:_=>[],private-notes.join(parbreak()));counter(footnote).update(n=>calc.max(0,n - 1))}],s:16pt,f:zh-sans,w:"bold"),centered:true,below:7pt,sticky:true)
  if has(cn) {pane(fs(cn,s:10.5pt),centered:true,below:3pt)}
  if has(affiliations()) {pane(fs([（#affiliations()）],s:10.5pt),centered:true,below:5pt)}
  {
   set text(font:zh-kai,size:9pt,top-edge:9pt)
   set par(leading:3pt,spacing:3pt,justify:true)
   row([摘要：],slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
   let cl=some("classification_code",[中图分类号：])
   let dc=some("document_code",[文献标志码：])
   if has(cl) or has(dc) {row([],if has(cl) and has(dc) {[#cl#h(2em)#dc]}else{if has(cl){cl}else{dc}})}
  }
 }

 {
  set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  let ae=slots.at("abstract-en",default:none)
  let et=val("title_en")
  if has(et) or has(ae) or meta.keywords_en_list.len()>0 {
   set text(font:latin-serif,lang:"en",size:9pt,top-edge:9pt)
   if has(et) {pane(fs(et,s:14pt,f:latin-serif,w:"bold"),centered:true,above:8pt,below:4pt,sticky:true)}
   if has(en) {pane(en,centered:true,below:3pt)}
   if has(affiliations(eng:true)) {pane([(#affiliations(eng:true))],centered:true,below:4pt)}
   row([Abstract: ],ae)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "))}
  }
 }
 v(4pt)
 slots.body
 if "acknowledgements" in slots and not meta.is_blind {pane(strong[致谢],above:8pt,below:3pt,sticky:true);slots.acknowledgements}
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
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  set text(font:zh-serif,size:9pt,top-edge:9pt)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  pane(fs([参考文献],s:9pt),above:8pt,below:4pt,sticky:true)
  manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries)
 }
}
