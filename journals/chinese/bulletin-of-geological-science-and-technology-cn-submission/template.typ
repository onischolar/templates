#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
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
 let corr=f("corresponding")
 let authors(en:false)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   align(if en{center}else{left},block(above:5pt,below:5pt,rows.map(x=>{
    let n=x.affiliation_list.map(u=>u.name).dedup().filter(u=>u in listed and (not en or tr(u)!=none)).map(u=>str(listed.position(c=>c==u)+1))
    [#x.at(field)#super([#n.join(",")#if corr==x.name{[∗]}])]
   }).join(if en{", "}else{"，"})))
   for (j,u) in listed.enumerate(){
    let label=if en{tr(u)}else{u}
    if present(label) and u in active{align(if en{center}else{left},block(above:1pt,below:4pt,[#(j+1). #label]))}
   }
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set page(paper:"a4",margin:15mm,header:align(center,{text(font:zh-serif,weight:"bold",size:10.5pt,[地质科技通报]);line(length:100%,stroke:.45pt)}),numbering:"1",number-align:center+bottom)
 set par.line(numbering:"1",numbering-scope:"document",number-clearance:3mm)
 show par.line:set text(size:8pt)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:10.5pt,spacing:10.5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:"1.1")
 show heading:it=>block(sticky:true,above:8pt,below:5pt,
  text(font:zh-sans,size:if it.level==1{14pt}else{10.5pt},weight:"bold",it))
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:18pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let structured(en:false)={
  let mode=f("kind")=="review"
  let tags=if en{if mode{("Objective/Significance","Analysis/Discussion/Progress","Conclusion/Prospect")}else{("Objective","Methods","Results","Conclusion")}}
   else{if mode{("目的/意义","分析/评论/进展","结论/展望")}else{("目的","方法","结果","结论")}}
  let keys=if en{("aim_en","method_en","result_en","close_en")}else{("aim","method","result","close")}
  let ks=if mode{(keys.at(0),keys.at(1),keys.at(3))}else{keys}
  let parts=ks.zip(tags).filter(((key,tag))=>present(f(key))).map(((key,tag))=>[【#tag】#f(key)])
  if parts.len()>0{parts.join([ ])}else{slot(if en{"abstract-en"}else{"abstract"})}
 }
 {
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  if present(meta.title){block(above:8pt,below:8pt,text(font:zh-sans,size:16pt,weight:"bold",[论文题目：#meta.title]))}
  authors()
  if named{
   field("第一作者：",f("first_bio"))
   field("∗通信作者：",f("corr_bio"))
   field("作者及合作者简介：",f("bio"))
   field("基金项目：",f("funding"))
  }
  field("摘要：",structured())
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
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
 if present(slot("appendix")){render-appendix(slot("appendix"), bare:{H[附录]})}
 if named and present(slot("acknowledgements")){field("致谢：",slot("acknowledgements"))}
 if named{field("利益冲突声明 Statement of Conflict of Interests：",f("conflict"))}
 if slots.bibliography not in (none,[]){
  H[参考文献：]
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,hanging-indent:1em)
  let translations=if present(f("translated_refs")){f("translated_refs").split("\n")}else{()}
  slots.at("bib_manual", default: none)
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
       entry.slice(k.len())+" (in Chinese with English abstract)."))
     }
    }
   })
  }
 }
 {
  set text(font:latin-serif,lang:"en")
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  if present(f("title_en")){full-title(f("title_en"),sz:14pt,face:latin-serif)}
  authors(en:true)
  if named{
   field("First author, E-mail: ",f("first_email"))
   field("∗ Corresponding author, E-mail: ",f("corr_email"))
  }
  field("Abstract: ",structured(en:true))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
