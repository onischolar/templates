#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let a=if meta.is_blind {()} else {meta.authors}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let txt(body,size:10.5pt,font:zh-serif,weight:"regular")=text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt,body)
 let folio=context {
  let n=counter(page).get().first()
  align(if calc.rem(n,2)==1 {right}else{left},txt(str(n),size:9pt))
 }
 show: oni-academic-defaults
 set document(title:meta.title,author:a.map(x=>x.name))
 set columns(gutter:21pt)
 set page(columns:2,paper:"a4",margin:(top:27mm,bottom:20mm,x:20mm),header:none,footer:folio,footer-descent:5mm,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 let grid-lead = 250mm / 47 - 10.5pt
 set par(first-line-indent:(amount:21pt,all:true),leading:grid-lead,spacing:grid-lead,justify:true)
 let by-author=a.map(x=>x.at("affiliation_list",default:()).filter(y=>has(y.name)))
 let keys=by-author.flatten().map(x=>x.name).dedup()
 let units=keys.map(k=>{
  let items=by-author.flatten().filter(x=>x.name==k)
  let trans=items.map(x=>get(x,"name_en")).filter(has)
  (cn:k,en:trans.at(0,default:none))
 })
 let nums(ik,eng:false)={
  let ii=by-author.at(ik).map(y=>keys.position(k=>k==y.name)+1).dedup()
  if eng {ii=ii.filter(i=>has(units.at(i - 1).en))}
  if units.len()>1 and ii.len()>0 {super(ii.map(str).join(","))}
 }
 let names(eng:false)=a.enumerate().map(((i,x))=>{
  let n=if eng {get(x,"name_en")}else{x.name}
  if has(n) {n+nums(i,eng:eng)}
 }).filter(has).join(if eng {[, ]}else{[，]})
 let addresses(eng:false)=units.enumerate().map(((i,u))=>{
  let s=if eng {u.en}else{u.cn}
  if has(s) {if units.len()>1 {[#(i+1). #s]}else{s}}
 }).filter(has).join(if eng {[; ]}else{[；]})
 let centered(c,size:10.5pt,font:zh-serif,weight:"regular",before:0pt,after:0pt)=block(width:100%,above:before,below:after,breakable:true,align(center,txt(c,size:size,font:font,weight:weight)))
 let fields(k,c,eng:false)=if has(c) {block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,spacing:6.2pt,leading:6.2pt);txt([#k#c],size:9pt,font:if eng {latin-serif.slice(0,2)}else{zh-serif})})}
 let extras=(("基金项目",val("funding")),("作者信息",val("author_profile")),("通信地址",val("contact_address")),("电子邮箱",val("contact_email")),("手机",val("contact_phone"))).filter(x=>has(x.last()))
 let title={
  centered(meta.title,size:22pt,after:5pt)
  if a.len()>0 {centered(names(),size:12pt,font:zh-fangsong,after:2pt)}
  if keys.len()>0 {centered(addresses(),after:5pt)}
  if "abstract" in slots {fields([摘要：],slots.abstract)}
  if meta.keywords.len()>0 {fields([关键词：],meta.keywords)}
  if has(val("title_en")) {centered(val("title_en"),size:9pt,font:latin-serif.slice(0,2),weight:"bold",before:4pt)}
  if has(names(eng:true)) {centered(names(eng:true),size:9pt,font:latin-serif.slice(0,2))}
  if has(addresses(eng:true)) {centered(addresses(eng:true),size:9pt,font:latin-serif.slice(0,2))}
  if "abstract-en" in slots {fields([Abstract: ],slots.at("abstract-en"),eng:true)}
  if has(val("keywords_en")) {fields([Keywords: ],val("keywords_en"),eng:true)}
 }
 place(top,scope:"parent",float:true,clearance:6pt,block(inset:(x:21pt),breakable:true,above:0pt,below:6pt,title))
 set heading(numbering:"1.1.1",supplement:[节])
 show heading: h=>{
  let l=h.at("depth",default:1)
  block(width:100%,above:4.7pt,below:4.7pt,sticky:true,{
   set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
   context txt([#if l<=3 and h.numbering!=none {[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}],font:if l<=2 {zh-sans}else{zh-serif})
  })
 }
 set figure(supplement: auto)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.caption:set text(font:zh-sans,size:9pt,top-edge:9pt)
 show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
 show table.cell.where(y:0):set text(font:zh-sans,size:9pt,top-edge:9pt)
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
 set math.equation(numbering:"(1)")
 {
  if not meta.is_blind and extras.len()>0 {
   set footnote(numbering:_=>[])
   footnote(extras.map(x=>[#x.first()：#x.last()]).join(linebreak()))
   context counter(footnote).update(n=>calc.max(0,n - 1))
  }
  slots.body
  if "acknowledgements" in slots and not meta.is_blind {block(sticky:true,above:4.7pt,txt([致谢],font:zh-sans));slots.acknowledgements}
  if slots.at("bibliography",default:none) not in (none,[]) or slots.bib_entries.len()>0 {
   block(sticky:true,above:4.7pt,txt([参考文献],size:9pt,font:zh-sans))
   set text(size:9pt,top-edge:9pt)
   set par(first-line-indent:0pt,leading:6.2pt,spacing:6.2pt)
   slots.at("bib_manual",default:none)
   oni-bib-default(mode:"hanging",entries:slots.bib_entries)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {render-appendix(slots.appendix)}
 }
}
