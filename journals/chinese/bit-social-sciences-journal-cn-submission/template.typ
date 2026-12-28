#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let people=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let primary(a)=aff(a).at(0,default:none)
 let unit-rows=people.map(primary).filter(ok)
 let keys=unit-rows.map(u=>u.name).dedup()
 let tr(k)=unit-rows.filter(u=>u.name==k).map(u=>u.at("name_en",default:none)).find(ok)
 let font=(latin-serif,zh-serif).flatten()
 let bold=latin-serif.slice(0,2)+zh-sans
 let txt(size,b,body)=text(font:if b{bold}else{font},size:size,weight:"regular",top-edge:size,bottom-edge:0pt,body)
 let space(size,pitch,body)={
  set par(first-line-indent:0pt,justify:false,leading:pitch - size,spacing:pitch - size)
  txt(size,false,body)
 }
 let field(k,v,after:0pt)=if ok(v){block(width:100%,above:0pt,below:after,[#txt(9pt,true,k)#v])}
 let head(s)=block(sticky:true,above:8pt,below:5pt,txt(9pt,true,s))
 let names(en:false)={
  let k=if en{"name_en"}else{"name"}
  let xs=people.filter(a=>ok(a.at(k,default:none)))
  if xs.len()>0{
   align(center,space(if en{10.5pt}else{14pt},18pt,xs.map(a=>{
    let u=primary(a)
    [#a.at(k)#if u!=none and keys.len()>1 and (not en or tr(u.name)!=none){super(str(keys.position(x=>x==u.name)+1))}]
   }).join(if en{", "}else{"，"})))
   let us=keys.enumerate().map(((i,u))=>{
    let nm=if en{tr(u)}else{u}
    if ok(nm){[#if keys.len()>1{[#(i+1). ]}#nm]}
   }).filter(ok)
   if us.len()>0{align(center,space(9pt,18pt,if en{[(#us.join("; "))]}else{[（#us.join("；")）]}))}
  }
 }
 let folio=context align(center,txt(9pt,false,counter(page).display("1")))
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",margin:(x:49.7pt,top:76pt,bottom:97pt),
  header-ascent:9pt,footer-descent:12.2pt,
  header:{
   align(center,txt(9pt,false,[北京理工大学学报（社会科学版）]))
   place(top+center,dy:72.5pt,line(length:453.45pt,stroke:.75pt))
  },footer:folio)
 set text(font:font,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35mm,stroke:.5pt),clearance:10pt,gap:3pt)
 show footnote.entry:set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let heading-parts=(slots.at("body",default:[]),slots.at("appendix",default:[])).filter(x=>x!=none).map(x=>if x.has("children"){x.children}else{(x,)}).flatten()
  let first-heading=heading-parts.find(x=>x.func()==heading and x.depth==1)
 let intro=first-heading!=none and first-heading.body==[引言]
 set heading(numbering:(..n)=>{
  let xs=n.pos()
  if xs.len()==1{
   let i=xs.first() - (if intro{1}else{0})
   if i>0{numbering("一、",i)}
  }else{numbering(if xs.len()==2{"（一）"}else if xs.len()==3{"1."}else{"（1）"},xs.last())}
 })
 show heading:set par(first-line-indent:0pt)
 show heading:set block(sticky:true,above:2pt,below:2pt)
 show heading.where(level:1):set block(sticky:true,above:7.8pt,below:7.8pt)
 show heading.where(level:1):set align(center)
 show heading.where(level:1):set text(font:bold,size:14pt,weight:"regular",top-edge:14pt,bottom-edge:0pt)
 show heading.where(level:2):set text(font:bold,size:10.5pt,weight:"regular")
 show heading.where(level:3):set text(font:font,size:10.5pt,weight:"regular")
 show heading.where(level:4):set text(font:font,size:10.5pt,weight:"regular")
 set table(stroke:(x,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:(x:4pt,y:3pt),align:center)
 show table:it=>block(stroke:(bottom:.5pt),space(9pt,14pt,it))
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>context align(center,space(9pt,14pt,txt(9pt,it.kind==table,[
  #if it.numbering!=none {it.supplement;it.counter.display(it.numbering);h(.7em)}#it.body
 ])))
 {
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt,justify:false)
  let extra=people.map(a=>{
   let head=primary(a)
   let rest=aff(a).map(u=>u.name).filter(u=>head!=none and u!=head.name).dedup()
   if rest.len()>0{[#a.name（#rest.join("、")）]}
  }).filter(ok)
  if named{space(9pt,16.55pt,{
   field("收稿日期：",m("received_date"),after:7.55pt)
   field("基金项目：",m("funding"),after:7.55pt)
   let b=((m("author_biography"),).filter(ok)+extra).join("；")
   field("作者简介：",b)
  })}
  let t=[#meta.title#if ok(m("subtitle")){linebreak();[——#m("subtitle")]}]
  align(center,block(sticky:true,above:15.6pt,below:6pt,txt(22pt,true,t)))
  names()
  space(9pt,18pt,{
   field("摘  要：",s("abstract"),after:9pt)
   if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"),after:9pt)}
   let codes=(("中图分类号：",m("clc")),("文献标识码：",if ok(s("abstract")){"A"}),("文章编号：",m("article_number"))).filter(((_,v))=>ok(v))
   if codes.len()>0{block(above:0pt,below:0pt,codes.map(((k,v))=>[#txt(9pt,true,k)#v]).join(h(1.8em)))}
  })
 }
 slots.body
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
 if ok(s("appendix")){render-appendix(s("appendix"), bare:{head[附录]})}
 {
  set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
  if named and ok(s("acknowledgements")){head[致谢];s("acknowledgements")}
  if slots.at("bibliography",default:none) not in (none,[]){
   head[参考文献：]
   space(9pt,18pt,{ {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})
  }
  if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
   if ok(m("title_en")){align(center,block(sticky:true,above:6pt,below:5pt,text(font:latin-serif,size:15pt,weight:"bold",m("title_en"))))}
   names(en:true)
   space(9pt,18pt,{
    field("Abstract: ",s("abstract-en"),after:9pt)
    if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
   })
  }
 }
}
