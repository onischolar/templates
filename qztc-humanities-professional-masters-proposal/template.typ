#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let ns=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let only(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=zh-strong
  let paper=(paper:"a4",margin:(x:28.5mm,y:25.4mm))
  let pb()=pagebreak(weak:true)
  let tx(c,size:12pt,b:false)=text(c,font:sf,size:size,weight:if b{"bold"}else{"regular"})
  let title(c,size:18pt)=align(center,tx(c,size:size,b:true))
  let fld(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:16pt)))
  set document(title:meta.title,author:ns)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    v(12mm);align(center,grid(columns:(12mm,70.5mm),column-gutter:.5mm,align:center+horizon,image("crest.jpg",width:12mm),image("wordmark.jpg",width:70.5mm)));v(18mm)
    align(center,tx([硕士学位论文开题报告],size:36pt));v(10mm)
    title([（专业学位　人文社科类）]);v(23mm)
    grid(columns:(30mm,1fr),column-gutter:3mm,align:left+bottom,tx([论文题目：],size:16pt),fld(meta.title))
    v(17pt)
    align(center,block(width:134mm,grid(columns:(30mm,1fr),row-gutter:12pt,column-gutter:3mm,align:left+bottom,
      tx([姓　　名：],size:16pt),fld(ns.join("、")),tx([学　　号：],size:16pt),fld(only("student_id")),
      tx([学　　院：],size:16pt),fld(g("college")),tx([专业类别：],size:16pt),fld(g("field")),
      tx([方　　向：],size:16pt),fld(g("direction")),tx([导　　师：],size:16pt),fld(only("supervisor")),
      tx([培养类别：],size:16pt),fld(g("training")),tx([填表日期：],size:16pt),fld(g("date")))))
  })
  set page(..paper,header:none,footer:context align(center,counter(page).display("1")),numbering:"1")
  counter(page).update(1)
  align(center,tx([泉州师范学院研究生处　制表],size:15pt));v(47mm);title([填　表　说　明]);v(18mm)
  {
    set text(size:15pt);set par(leading:16pt,spacing:16pt,first-line-indent:(amount:1.4em,all:true))
    [1. 研究生论文写作工作，必须通过开题报告会审核后方可开始。]
    parbreak();[2. 本表一式两份，学院留存一份，留存学位档案一份。]
    parbreak();[3. 研究生培养类别是指学术学位硕士、专业学位硕士、同等学力硕士。]
    parbreak();[4. 具体页数随内容附加。]
    parbreak();[5. 用 A3 纸打印、装订。]
  }
  pb()
  let lead(c)=block(sticky:true,above:8pt,below:5pt,tx(c,size:14pt,b:true))
  v(34mm)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let seq=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    block(sticky:true,above:8pt,below:5pt,text(seq+h.body,font:hf,size:12pt,weight:"bold"))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  block(width:100%,stroke:.5pt,inset:4pt,breakable:true,{
  for (k,t) in (("literature-review",[一、文献综述]),("rationale",[二、立论依据]),("research-contents",[三、研究内容]),
      ("methods",[四、研究方法]),("innovation",[五、创新之处]),("schedule",[六、工作计划])){
    lead(t);if has(k){s(k)}
    if k=="research-contents"{s("body")}
  }
  lead([七、主要参考文献])
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt)
  }
  if not meta.is_blind{
    v(15pt);lead([导师意见：]);if has("advisor-review"){s("advisor-review")}else{v(20mm)}
    align(right,[导师签名：　　　　　　　　　])
  }
  })
  if not meta.is_blind{
    pb()
    lead([考评小组考评意见])
    table(columns:(1fr,1fr),inset:6pt,stroke:.5pt,align:left+horizon,
      [考评项目],[评议意见],
      ..([论文选题的意义和价值],[创新性及与行业应用结合紧密度],[论文难度与工作量是否适度],
      [研究方案的可行性],[研究计划和方案安排的合理性],[开题报告文字表述清晰性、论证严密性和逻辑性])
      .enumerate().map(((i,t))=>(t,if i==2{[□偏高　□适当　□偏低　□低]}else{[□好　□较好　□一般　□较差]})).flatten())
    v(15pt);title([开题报告考评小组考评结果],size:14pt);v(10pt)
    [审核小组结论：　通过（　）　　不通过（　）]
    v(10pt);lead([考评小组意见：]);if has("panel-opinion"){s("panel-opinion")}else{v(17mm)}
    align(right,[组长签字：　　　　　　　　年　　　月　　　日])
    v(10pt);lead([学院意见：]);if has("faculty-opinion"){s("faculty-opinion")}else{v(17mm)}
    align(right,[负责人签字：　　　　　　　　（公章）]);v(7pt);align(right,[年　　　月　　　日])
  }
  if has("appendix"){pb();heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
