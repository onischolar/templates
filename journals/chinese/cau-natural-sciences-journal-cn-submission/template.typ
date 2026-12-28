#import "/__oni__/prelude.typ": *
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
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let tr(v)={
  let e=units.find(u=>u.name==v and present(u.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let authors(en:false)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let parse-surnames=if present(f("name_surnames")){f("name_surnames").split("\n")}else{()}
  let marked(x)={
   let k=x.name+"="
   let row=parse-surnames.find(v=>v.starts-with(k))
   let en=x.at("name_en",default:none)
   if row!=none and en!=none{
    let surname=row.slice(k.len())
    if surname!="" and en.starts-with(surname+" "){upper(surname)+en.slice(surname.len())}else{en}
   }else{en}
  }
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   let sz=if en{10.5pt}else{12pt}
   align(center,block(above:5pt,below:6pt,text(size:sz,top-edge:sz,bottom-edge:0pt,rows.map(x=>{
    let n=x.affiliation_list.map(u=>u.name).dedup().filter(u=>u in listed and (not en or tr(u)!=none)).map(u=>str(listed.position(c=>c==u)+1))
    [#if en{marked(x)}else{x.name}#if n.len()>0 or x.name==f("corresponding"){super(n.join(",")+if x.name==f("corresponding"){"*"}else{""})}]
   }).join(if en{", "}else{"，"}))))
   let aff=listed.enumerate().map(((j,u))=>{
    let v=if en{tr(u)}else{u}
    if present(v) and u in active{[#[#(j+1).]#v]}
   }).filter(v=>v!=none)
   if aff.len()>0{align(center,block(above:2pt,below:7pt,text(size:9pt,top-edge:9pt,bottom-edge:0pt,[（#aff.join(if en{"; "}else{"；"})）])))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:10.5pt,weight:"bold",x))
 set page(paper:"a4",margin:(left:51.05pt,right:45.35pt,top:70.9pt,bottom:56.7pt),header:none,footer:context align(center,text(font:latin-serif,size:9pt,str(counter(page).get().first()))),footer-descent:12%,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:5.1pt,spacing:5.1pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:"1.1")
 show heading:it=>context {
  let n=numbering(it.numbering,..counter(heading).at(it.location()))
  let face=if it.level==3{zh-kai}else{zh-sans}
  let sz=if it.level==1{12pt}else{10.5pt}
  let heading-line=text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if it.level==3{"regular"}else{"bold"},[#n#h(1em)#it.body])
  if it.level==3{heading-line + h(1em)}else{block(sticky:true,above:8pt,below:5pt,{set par(first-line-indent:0pt);heading-line})}
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(2em)])
 show figure.caption:it=>context{
  let table-mode=it.kind==table
  let n=it.counter.get().first()
  let label=if table-mode{"表"}else{"图"}
  let en=if table-mode{"Tab."}else{"Fig."}
  let k=label+str(n)+"="
  let rows=if present(f("captions_en")){f("captions_en").split("\n")}else{()}
  let row=rows.find(v=>v.starts-with(k))
  let title=[#label#n#h(1em)#it.body]
  align(center,block(sticky:table-mode,above:4pt,below:4pt,[
   #set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
   #set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   #text(font:zh-sans,weight:"bold",title)
   #if row!=none{linebreak();text(font:latin-serif,[#en#n#h(2em)#row.slice(k.len())])}
   #if present(f("caption_notes")){
    let note=f("caption_notes").split("\n").find(v=>v.starts-with(k))
    if note!=none{linebreak();text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt,note.slice(k.len()))}
   }
  ]))
 }
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:16pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 {
  set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt,justify:false)
  full-title(meta.title)
  authors()
  field(text(font:zh-sans,[摘  要]),slot("abstract"))
  if meta.keywords_list.len()>0{field(text(font:zh-sans,[关键词]),meta.keywords_list.join("；"))}
  let tags=((f("clc"),"中图分类号"),(f("article_code"),"文章编号"),(f("doc_code"),"文献标志码")).filter(((v,k))=>present(v))
  if tags.len()>0{block(above:5pt,below:6pt,tags.map(((v,k))=>[#text(font:zh-sans,weight:"bold",k)#h(.5em)#v]).join(h(1em)))}
  {
   set text(font:latin-sans,lang:"en",size:9pt,top-edge:9pt,bottom-edge:0pt)
   if present(f("title_en")){full-title(f("title_en"),sz:16pt,face:latin-sans)}
   authors(en:true)
   field("Abstract  ",slot("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Keywords  ",meta.keywords_en_list.join("; "))}
  }
  let trace=((f("received"),"收稿日期："),(f("funding"),"基金项目："),(f("first_author"),"第一作者："),(f("corr_author"),"通讯作者："),(f("author_address"),"负责修改作者姓名及详细通信地址："))
  let filled=trace.filter(((v,k))=>present(v))
  if named and filled.len()>0{footnote(numbering:_=>[],filled.map(((v,k))=>[#k#v]).join(linebreak()))}
 }
 v(8pt)
 oni-run-in-headings(slots.body,levels:(3,))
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
 if present(slot("appendix")){render-appendix(slot("appendix"), bare:{H[附录]}, transform:x=>oni-run-in-headings(x,levels:(3,)))}
 if named and present(slot("acknowledgements")){field("致谢: ",slot("acknowledgements"))}
 if slots.at("bibliography",default:none) not in (none,[]){
  H[参考文献:]
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt,hanging-indent:1em)
  slots.at("bib_manual",default:none)
  let translations=if present(f("translated_refs")){f("translated_refs").split("\n")}else{()}
  for e in slots.bib_entries{
   block(width:100%,breakable:true,below:4pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    if e.label!=none{[#e.label#h(.45em)]}
    e.body
    if e.lang=="zh" and e.key!=""{
     let k=e.key+"="
     let entry=translations.find(row=>row.starts-with(k))
     if entry!=none{
      block(inset:(left:1.5em),above:3pt,below:3pt,text(lang:"en",font:latin-serif,
       entry.slice(k.len())))
     }
    }
   })
  }
 }
 if named and (present(f("first_bio")) or present(f("corr_bio"))){
  set text(font:zh-fangsong,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:6.6pt,spacing:6.6pt,first-line-indent:0pt)
  field("第一作者简介：",f("first_bio"))
  field("通讯作者简介：",f("corr_bio"))
 }
}
