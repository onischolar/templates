#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  let applicant=authors.at(0,default:(:))
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],none,())
  let nm(a)=a.at("name",default:"")
  let units(a)=a.at("affiliation_list",default:()).map(x=>x.name).dedup().join("；")
  let category=("key":"重点项目","general":"一般项目","young":"青年项目","west":"西部项目")
  let kind=if has(val("project_category")) {category.at(val("project_category"),default:"")} else {""}
  let face=zh-sans
  let body-step=if blind{20pt}else{22.05pt}
  let body-gap=body-step - 12pt
  let fonted(size,body,face:face,bold:false)=text(font:face,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},body)
  let bar(x)=block(stroke:(bottom:.6pt),width:100%,inset:(bottom:2pt),{set par(leading:4pt,spacing:4pt);fonted(16pt,if has(x){x}else{[ ]})})
  let framed(x,min:0pt,w:466.3pt)=block(width:100%,breakable:true,stroke:1pt,inset:(x:6pt,y:6pt),context {let h=measure(block(width:w,x)).height;x;if h < min {v(min - h)}})
  let section(t)=block(sticky:true,above:11pt,below:10pt,fonted(16pt,t))
  let caps(t)=block(sticky:true,above:body-gap,below:body-gap,[#strong(t)])
  let flow(t)=block(width:100%,breakable:true,above:0pt,below:0pt,{
    set par(first-line-indent:(amount:24pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    t
  })
  let item(n,t,x)={
    caps([#n. [#t]])
    if has(x) {flow(x)}
  }
  set document(title:meta.title,author:authors.map(nm))
  set text(font:face,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:body-gap,spacing:body-gap,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading:set block(above:body-gap,below:body-gap,sticky:true)
  show figure:set block(above:body-step,below:body-step)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.55pt,inset:(x:5pt,y:4pt))
  set footnote(numbering:"1")
  let proposal={
    set par(first-line-indent:0pt)
    item(1,[选题说明],slot("topic-note"))
    item(2,[选题依据],slot("literature-context"))
    item(3,[研究内容],slot("body"))
    item(4,[创新之处],slot("originality"))
    item(5,[预期成果],slot("deliverables"))
    caps([6. [参考文献]])
    if has(slot("bibliography")) {render-bib(slot("bibliography"))}
  }
  if blind{
    set page(paper:"a4",margin:(x:45.7pt,top:72.05pt,bottom:62.5pt),footer-descent:34%,footer:align(center,fonted(10.5pt,context counter(page).display("1"),face:latin-serif)))
    align(center,fonted(18pt,[国家社会科学基金年度项目课题论证活页],bold:true))
    v(13.7pt)
    framed({
      block(stroke:(bottom:.55pt),width:100%,inset:(top:0pt,bottom:6pt),fonted(15pt,[课题名称：#meta.title]))
      v(12pt)
      block(width:100%,fonted(10.5pt,[本活页根据下列提纲撰写，须与《申请书》表二一致。
      #linebreak()总字数不超过 7000 字，选题说明不超过 300 字。],bold:true))
      v(12pt)
      proposal
    },min:582pt,w:492pt)
    block(above:12pt,fonted(10.5pt,[说明：不得出现可能透露申请人身份的信息。课题名称须与《申请书》一致，一般不加副标题。]))
  } else {
    {
      set page(paper:"a4",margin:(x:74.5pt,top:85.1pt,bottom:105.4pt))
      set par(first-line-indent:0pt,justify:false,spacing:0pt)
      grid(columns:(152pt,1fr,152pt),
        table(columns:(70pt,82pt),align:center+horizon,inset:(y:9pt),fonted(10.5pt,[项目登记号]),[]),[],
        table(columns:(70pt,82pt),align:center+horizon,inset:(y:9pt),fonted(10.5pt,[项目序号]),[]))
      v(90pt)
      align(center,fonted(26pt,[2026 年国家社会科学基金],bold:true))
      v(14pt)
      align(center,fonted(26pt,[年度项目申请书],bold:true))
      context {
      let inst=if has(val("institution")){val("institution")}else{units(applicant)}
      let wide=measure(fonted(16pt,meta.title)).width > 276pt or measure(fonted(16pt,inst)).width > 276pt
      v(if wide{60pt}else{92pt})
      for (label,value) in (([学科分类],val("discipline")),([项目类别],kind),([课题名称],meta.title),([申 请 人],nm(applicant)),([责任单位],inst),([填表日期],val("fill_date"))){
        pad(left:38.3pt,right:30pt,grid(columns:(101pt,1fr),align:left+horizon,fonted(16pt,label,bold:true),bar(value)))
        v(if wide{15.2pt}else{29.8pt})
      }
      }
      v(1fr)
      align(center,fonted(16pt,[全国哲学社会科学工作办公室]))
      v(15.2pt)
      align(center,fonted(16pt,[2026 年 5 月制]))
    }
    {
      set page(paper:"a4",margin:(x:58.5pt,top:85.1pt,bottom:75pt),footer:align(center,fonted(9pt,context counter(page).display("1"),face:latin-serif)))
      section([一、数据表])
      table(columns:(66pt,1fr),inset:(x:6pt,y:7pt),[课题名称],meta.title,[项目类别],kind,[课题负责人],nm(applicant),[工作单位],units(applicant))
      set text(size:10.5pt,top-edge:10.5pt)
      let members=authors.slice(calc.min(1,authors.len()))
      if members.len()>0 {
        table(columns:(62pt,70pt,1fr,87pt),align:left+horizon,inset:(x:5pt,y:6pt),
          table.header([课题组成员],[姓名],[工作单位],[本人签字]),
          ..members.map(a=>([],nm(a),units(a),[])).flatten())
      }
      set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
      section([二、课题设计论证])
      framed(proposal)
      section([三、研究基础])
      framed({
        set par(first-line-indent:0pt)
        item(1,[学术简历],slot("academic-cv"))
        item(2,[前期成果],slot("prior-results"))
        item(3,[承担项目],slot("other-projects"))
        item(4,[与已承担项目或博士论文的关系],slot("relationship"))
      })
    }
  }
}
