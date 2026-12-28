
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 let song=zh-serif
 let black=zh-strong
 let fang=zh-fangsong
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
 let ok(x)=x!=none and x!="" and x!=[]
 let m(x)=meta.at(x,default:none)
 let s(x)=slots.at(x,default:[])
 let q(v,z,font:song,bold:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let people=if meta.is_blind{()}else{meta.authors}
 let ul(a)=a.affiliation_list.filter(u=>ok(u.name))
 let units=people.map(ul).flatten().map(v=>v.name).dedup()
 let idx(u)=units.position(v=>v==u)+1
 let en-unit(u)={
  let a=people.map(ul).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if a!=none{a.name_en}
 }
 let marks(a,en:false)={
  let x=ul(a).map(v=>v.name).dedup().filter(v=>not en or en-unit(v)!=none)
  if units.len()>1 and x.len()>0{super(x.map(v=>str(idx(v))).join(","))}
 }
 let mid(x,below:6pt)=if ok(x){block(width:100%,sticky:true,below:below,{
  set par(first-line-indent:0pt,justify:false)
  align(center,x)
 })}
 let row(label,value,follow:false)=if ok(value){
  set par(first-line-indent:0pt)
  let body=[#strong(label)#value]
  if follow{block(width:100%,sticky:true,breakable:true,body)}else{body;parbreak()}
 }
 set footnote.entry(separator:line(length:31%,stroke:.37pt),indent:0pt,clearance:6pt)
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set heading(numbering:"1.1")
 show heading:it=>block(width:100%,sticky:true,above:10pt,below:7.5pt,{
  set par(first-line-indent:0pt,justify:false)
  q(if it.level<=3{it}else{it.body},if it.level==1{14pt}else{10.5pt},font:black,bold:it.level<=3)
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(inset:(x:4pt,y:3pt),stroke:none)
 show table.cell:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
 show table:t=>{
  let g=t.children.find(v=>v.func()==table.header)
  if g!=none and not t.children.any(v=>v.func()==table.hline or v.func()==table.vline){
   let top=table.header(repeat:true,table.hline(stroke:.8pt),..g.children,table.hline(stroke:.45pt))
   table(columns:t.columns,align:t.align,inset:t.inset,..t.children.map(v=>if v==g{top}else{v}),table.hline(stroke:.8pt))
  }else{t}
 }
 if m("submission_stage")=="revised"{row([稿件编号：],m("manuscript_id"))}
 let questions=(
  [本文要解决什么科学问题？],
  [如何解决？],
  [本文的创新性贡献是什么？正文相应文字标蓝，并在摘要中体现。],
  [本文写作是否使用了 AI？参与程度和范围是什么？],
  [是否有类似的中文综述评论？主要区别是什么？],
  [是否有类似的外文综述评论？主要区别是什么？],
  [参考文献是否以近5年为主？如否，请说明。],
  [引述是否有不注明出处或直接翻译他人句段的情形？],
  [摘要是否有实质性内容？],
  [引文和文末参考文献是否一一对应并符合格式？],
  [英文文题和摘要是否请英语好的专业人士把关？],
  [作者、单位、基金号及文件属性等身份信息是否已删除？],
  [如适用，是否已提醒导师按编辑部要求发信？],
  [是否已按要求另行提交稿件不涉密证明？],
)
 let years=("recent","mid","early")
 let counts(role)=years.map(y=>m("counts_"+role+"_"+y))
 let check-data=questions.enumerate().map(((j,v))=>m("self_check_"+str(j+1)))
 if check-data.any(ok) or (counts("review")+counts("empirical")).any(ok){
  mid(q([综述评论类论文自检报告],14pt,bold:true),below:8pt)
  set par(first-line-indent:0pt)
  for (j,question) in questions.enumerate(){
   block(width:100%,sticky:true,above:7.5pt,below:3pt,[#str(j+1). #question])
   let answer=check-data.at(j)
   par([答：#if ok(answer){answer}])
   if j==6{
    table(
     columns:(.85fr,1.15fr,1fr,1fr,1fr),align:center+horizon,stroke:none,
     table.header(repeat:true,table.hline(start:2,stroke:.55pt),
      table.cell(colspan:2,rowspan:2,[]),table.cell(colspan:3,[文献年代]),
      table.hline(start:2,stroke:.4pt),[2022–2026],[2017–2021],[2017年前],
      table.hline(stroke:.55pt)),
     table.cell(rowspan:2,[文献类型]),[理论性综述],..counts("review").map(v=>if ok(v){v}else{[]}),
     table.hline(start:1,stroke:.4pt),[实证研究报告],..counts("empirical").map(v=>if ok(v){v}else{[]}),
     table.hline(stroke:.55pt),
    )
   }
  }
  v(10pt)
 }
 mid(q(meta.title,18pt,font:black,bold:true))
 if people.len()>0{
  mid(q(people.map(a=>[#a.name#marks(a)]).join("，"),12pt,font:fang))
  if units.len()>0{
   mid(q([（#units.map(u=>[#if units.len()>1{super(str(idx(u)))}#u]).join("；")）],9pt))
  }
 }
 row([摘　要：],s("abstract"))
 row([关键词：],meta.keywords_list.join("；"))
 row([分类号：],m("clc"))
 if not meta.is_blind{
  row([基金项目：],m("funding"))
  let a=people.find(x=>x.name==m("corresponding_author"))
  if a!=none {row([通信作者：],[#a.name#if ok(a.at("email",default:none)){[，#a.email]}])}
 }
 let escaped(t)=t.clusters().map(c=>if c in ("\\","[","]","(",")","{","}",".","^","$","*","+","?","|"){ "\\"+c }else{c}).join()
 let hi=m("innovation_passages")
 if ok(hi){
  let pats=hi.split("\n").filter(ok).map(escaped)
  if pats.len()>0 {
   show regex(pats.join("|")):set text(fill:rgb("#0000ff"))
   s("body")
  }else{s("body")}
 }else{s("body")}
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
 if ok(s("appendix")){render-appendix(s("appendix"), bare:{block(sticky:true,q([附录],10.5pt,font:black,bold:true))})}
 if not meta.is_blind and ok(s("acknowledgements")){row([致谢：],s("acknowledgements"))}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,above:9pt,below:7.5pt,q([参考文献],14pt,font:black,bold:true))
  set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
  slots.at("bib_manual", default: none)
  oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:16pt,leading:6pt,entry-spacing:6pt)
 }
 if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(9pt)
  set text(font:latin-serif,lang:"en")
  mid(q(m("title_en"),14pt,font:latin-serif,bold:true))
  let English=people.filter(a=>ok(a.at("name_en",default:none)))
  if English.len()>0{
   mid(q(English.map(a=>[#a.name_en#marks(a,en:true)]).join(", "),10.5pt,font:latin-serif))
   let real=English.map(ul).flatten().map(u=>u.name).dedup()
   let texts=units.filter(u=>u in real and en-unit(u)!=none).map(u=>[#if units.len()>1{super(str(idx(u)))}#en-unit(u)])
   if texts.len()>0{mid(q([( #texts.join("; ") )],7.5pt,font:latin-serif))}
  }
  row([Abstract: ],s("abstract-en"),follow:meta.keywords_en_list.len()>0)
  row([Key words: ],meta.keywords_en_list.join("; "))
 }
}
