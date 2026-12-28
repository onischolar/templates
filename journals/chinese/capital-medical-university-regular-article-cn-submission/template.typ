#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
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
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let flagged=au.filter(a=>a.at("corresponding",default:false)==true)
 let cor=if has(val("corresponding_author")) {au.find(a=>a.name==val("corresponding_author"))}else if flagged.len()==1 {flagged.first()}else{none}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-serif}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 {ids.join(",")}else{""})+(if cor!=none and a==cor {"*"}else{""})
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(11pt,names.join(if english {", "}else{"，"}),font:f),below:4pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9.5pt,if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:f),below:7pt)}
   }
 }
 let vocab(english:false)=if english {(("objective_en",[Objective]),("methods_en",[Methods]),("results_en",[Results]),("conclusion_en",[Conclusion]))}else{(("objective_cn",[目的]),("methods_cn",[方法]),("results_cn",[结果]),("conclusion_cn",[结论]))}
 let summary-text(english:false)={
  let old=slots.at(if english {"abstract-en"}else{"abstract"},default:none)
  if has(old) {old}else{
    vocab(english:english).filter(m=>has(val(m.first()))).map(m=>[#strong(m.last())#(if english {[: ]}else{[　]})#val(m.first())]).join(if english {[ ]}else{[　]})
  }
 }
 let row(k,v,english:false,size:10.5pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:15pt - size,spacing:15pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt)
 set heading(numbering:"1.1")
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {9pt}else{5pt},below:4.5pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(.5em)}#it.body],font:if d<=2 {zh-sans}else{zh-serif}))
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(12pt,k,font:zh-sans))
 {
   set par(first-line-indent:0pt)
   centerline(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:9pt)
   byline()
   if named {
    let mail=if cor==none {""}else{get(cor,"email")}
    let bio=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
    if has(val("funding_cn")) or has(val("funding_en")) or has(mail) or has(bio) {
      block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{
       row([基金项目：],val("funding_cn"),size:9pt,below:3pt)
       row([Funding: ],val("funding_en"),english:true,size:9pt,below:3pt)
       row([第一作者简介：],bio,size:9pt,below:3pt)
       if has(mail) {row([\*通信作者：],[#cor.name，E-mail: #mail],size:9pt,below:0pt)}
      }))
      counter(footnote).update(0)
    }
   }
   row([摘　要：],summary-text())
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
   row([中图分类号：],val("classification_code"))
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:6pt)}
   byline(english:true)
   row([Abstract: ],summary-text(english:true),english:true)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true)}
 }
 slots.body
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {section[参考文献];manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)}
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
 if "appendix" in slots {render-appendix(slots.appendix, bare:{section[附录]})}
 if named {
   if au.len()>1 {row([作者贡献说明：],val("contributions"))}
   row([利益冲突：],val("conflicts"))
 }
}
