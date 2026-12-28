#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:12pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt);set text(size:12pt,top-edge:12pt,bottom-edge:0pt);[#txt(k,s:12pt,f:zh-serif,w:"bold")#v]})}
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:90pt,right:87pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:true)
 let section(c)=line(txt(c,s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)
 let un=authors.map(a=>a.at("affiliation_list",default:())).flatten()
 let keys=un.map(u=>u.name).dedup()
 let names(eng:false)=authors.map(a=>{
   let n=get(a,if eng {"name_en"}else{"name"})
   let indices=a.at("affiliation_list",default:()).map(u=>u.name).dedup().filter(k=>k in keys and (not eng or un.any(u=>u.name==k and has(get(u,"name_en"))))).map(k=>keys.position(x=>x==k)+1)
   if has(n) {[#n#if indices.len()>0 {super(indices.map(str).join(","))}]}
 }).filter(has).join(if eng {", "}else{"，"})
 let addresses(eng:false)=keys.enumerate().map(((i,k))=>{
   let s=if not eng {k}else {un.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)}
   if has(s){[#(i+1) #s]}
 }).filter(has).join(if eng {"; "}else{"；"})
 set heading(numbering:"1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {11.4pt}else{7.8pt},below:3.6pt,txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.55em)}#hd.body],s:12pt,f:zh-serif))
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
 show figure.caption:set text(size:12pt,font:zh-serif,top-edge:12pt,bottom-edge:0pt)
 show table:set text(size:12pt,font:zh-serif,top-edge:12pt,bottom-edge:0pt)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(meta.title,s:12pt),below:8pt,centered:false,sticky:true)
   if has(names()) {line(txt(names(),s:12pt),below:8pt)}
   if has(addresses()) {line(txt(addresses(),s:12pt),below:13pt)}
   if named {
     row("基金项目：",val("funding"))
     row("第一作者：",val("author_biography"))
     row("通信作者：",val("correspondent"))
   }
   if has(slots.at("abstract",default:none)) {line({set par(leading:6pt,spacing:6pt,justify:true);[#strong[摘 要　]#slots.abstract]},above:13pt)}
   if meta.keywords_list.len()>0 {row("关键词　",meta.keywords_list.join("；"))}
 }

 v(9pt)
 {
   set par(first-line-indent:(amount:24pt,all:true))
   show figure:set par(first-line-indent:0pt)
   show table.cell:set par(first-line-indent:0pt)
   let parts=if slots.body.has("children"){slots.body.children}else{(slots.body,)}
   for it in parts{
     if it.func()==heading and it.depth==1 and it.body==[引言]{
       set heading(numbering:none)
       it
     }else{it}
   }
 }

 if slots.at("bibliography",default:none) not in (none,[]) {
   set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
   set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
   line(txt([参考文献],s:12pt,f:zh-serif),above:10pt,below:5pt,sticky:true)
   { {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 }

 if named {row("致谢：",slots.at("acknowledgements",default:none))}
 {
   let en-title=val("title_en")
   let ae=slots.at("abstract-en",default:none)
   set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:3.6pt)
   set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
   if has(en-title) {line(txt(en-title,s:12pt,f:latin-serif),above:14pt,below:3.6pt,sticky:true)}
   if has(names(eng:true)) {line(names(eng:true),above:if has(en-title){0pt}else{14pt},below:0pt,sticky:true)}
   if has(addresses(eng:true)) {line(addresses(eng:true),below:0pt,sticky:true)}
   if has(ae) {line([#strong[Abstract: ]#ae])}
   if meta.keywords_en_list.len()>0 {line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],above:3pt)}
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
