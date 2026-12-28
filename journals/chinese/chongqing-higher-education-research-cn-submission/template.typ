#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let row(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,breakable:true,above:above,below:below,sticky:sticky,if centered {align(center,c)}else{c})
 let labelrow(l,x)=if has(x) {row([#strong(l)#x])}
 let fields=(("收稿日期：","received_date"),("基金项目：","funding"),("作者简介：","author_biography"),("通信作者：","corresponding_details"))
 let private=if named {fields.filter(p=>has(val(p.last())))}else{()}
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let group=au.filter(a=>has(get(a,k)))
   let active=group.map(own).flatten().dedup()
   if group.len()>0 {
    let names=group.map(a=>{
      let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
      [#get(a,k)#if units.len()>1 and ids.len()>0 {super(typographic:false,size:.58em,ids.join(","))}]
    })
    row(txt(names.join(if english {", "}else{"，"}),s:if english {10.5pt}else{12pt},f:if english {latin-serif}else{zh-serif}),centered:true,below:if english {9pt}else{17.5pt})
    let lowers=units.filter(u=>u in active and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if lowers.len()>0 {
      row(if english {emph(txt([(#lowers.join("; "))],s:9pt,f:latin-serif))}else{txt([（#lowers.join("；")）],s:9pt)},centered:true,below:if english {10pt}else{16pt})
    }
   }
 }
 show:oni-academic-defaults
 set document(title:meta.title,author:au.map(a=>a.name))
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
 set page(paper:"a4",margin:(left:56.7pt,right:70.9pt,top:72pt,bottom:59.5pt),
   header:none,footer-descent:0pt,
   footer:context {place(top+center,dy:11pt,txt(counter(page).display("1"),s:9pt,f:latin-serif))})
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
 set heading(numbering:(..ns)=>{
   let ls=ns.pos()
   let k=ls.last()
   if ls.len()==1 {numbering("一、",k)}else if ls.len()==2 {numbering("（一）",k)}else if ls.len()==3 {numbering("1.",k)}else{numbering("（1）",k)}
 })
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   let b=txt([#if hd.numbering!=none {counter(heading).display(hd.numbering)}#hd.body],s:if d==1 {14pt}else if d==2 {12pt}else{10.5pt},f:if d==1 {zh-sans}else if d>=3 {zh-kai}else{zh-serif},w:"bold")
   block(sticky:true,above:if d==1 {4.5pt}else{3pt},below:if d==1 {1pt}else if d==2 {3pt}else{4.5pt},if d==1 {align(center,b)}else{pad(left:21pt,b)})
 }
 set table(stroke:none,inset:(x:4pt,y:2.5pt))
 show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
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
 {
  set par(first-line-indent:0pt,justify:false)
  row(txt([#meta.title#if private.len()>0 {footnote({
    for p in private {labelrow(p.first(),val(p.last()))}
  })}],s:14pt,w:"bold"),centered:true,below:17.5pt)
  if has(val("subtitle")) {row(txt([——#val("subtitle")],s:14pt),centered:true,below:17.5pt)}
  byline()
  {
   set par(first-line-indent:(amount:20.6pt,all:true),justify:true)
   labelrow("摘  要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {labelrow("关键词：",meta.keywords_list.join("；"))}
   row([#if has(val("clc")) {[#strong[中图分类号：]#val("clc")#h(1em)]}#strong[文献标志码：] A])
  }
 }
 v(9pt)
 slots.body
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
  set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  row(txt([参考文献：],w:"bold"),above:12pt,below:7.5pt,sticky:true)
  slots.at("bib_manual",default:none);oni-bib-default(mode:"hanging",entries:slots.bib_entries)
 }
 if has(val("title_en")) or has(val("subtitle_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
   pagebreak(weak:true)
   set text(font:latin-serif,lang:"en",size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
   if has(val("title_en")) {row(txt(val("title_en"),s:12pt,f:latin-serif),centered:true,below:9pt)}
   if has(val("subtitle_en")) {row(txt([——#val("subtitle_en")],f:latin-serif,w:"bold"),centered:true,below:9pt)}
   byline(english:true)
   set par(first-line-indent:(amount:15.4pt,all:true))
   if has(slots.at("abstract-en",default:none)) {row([#txt([Abstract: ],f:latin-serif,w:"bold")#slots.at("abstract-en")],below:6pt)}
   if meta.keywords_en_list.len()>0 {row([#txt([Key words: ],f:latin-serif,w:"bold")#meta.keywords_en_list.join("; ")])}
 }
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
