#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()} else {meta.at("authors",default:())}
  let applicant=authors.at(0,default:(:))
  let nm(a)=a.at("name",default:"")
  let unit(a)=a.at("affiliation_list",default:()).map(z=>z.name).dedup().join("；")
  let val(k)=meta.at(k,default:"")
  let doc(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],none)
  let txt(sz,x,f:zh-serif,w:"regular")=text(font:f,size:sz,top-edge:sz,bottom-edge:0pt,weight:w,x)
  let centered(sz,x,w:"regular")=align(center,txt(sz,x,w:w))
  let title(t)=block(sticky:true,above:4pt,below:7pt,txt(15pt,t,f:zh-sans))
  let caption(n,label,h,k) = {
    block(sticky:has(doc(k)),above:0pt,below:8pt,[#str(n). [#strong(label)] #h])
    if has(doc(k)) {doc(k)}
  }
  let frame(x,w:500pt,min:0pt,flex:false)=context {
    let used=measure(block(width:w,x)).height
    let grow=used+28pt>=min or (flex and query(footnote).len()>0)
    block(width:100%,height:if grow {auto}else{min},breakable:grow,stroke:.75pt,inset:(x:7pt,y:8pt),x)
  }
  let mark=image(if blind{"watermark-blind.svg"}else{"watermark-named.svg"},width:210mm,height:297mm)
  let pg(x,y,b,body)=page(paper:"a4",margin:(left:x,right:y,top:if blind{72.05pt}else{53.85pt},bottom:b),
    background:mark,footer:align(center,txt(9pt,context counter(page).display("1"),f:latin-serif)),body)
  let render-outcomes(identified)={
    let keys=if identified{("title","format","level","due","person")}else{("title","format","level","due")}
    let rs=range(1,5).map(i=>{
      let fields=keys.map(k=>val("outcome_"+str(i)+"_"+k))
      (if fields.any(has){str(i)}else{[]},..fields)
    })
    table(columns:if identified{(38pt,1fr,68pt,67pt,72pt,67pt)}else{(38pt,1fr,68pt,68pt,119pt)},
      align:left+horizon,inset:(x:5pt,y:8pt),stroke:.55pt,
      table.header([序号],[成果名称],[成果形式],[成果等级],[完成时间],..if identified{([负责人],)}else{()}),
      ..rs.flatten())
  }
  let justify = {
    caption(1,[选题说明],[具体问题、研究视角和核心概念（300 字以内）。],"topic")
    caption(2,[选题依据],[相关研究的学术史梳理及进展、独到的学术与应用价值。],"literature")
    caption(3,[研究内容],[目标、重点难点、整体框架、研究计划及可行性；框架列提纲或目录。],"body")
    caption(4,[创新之处],[学术观点、研究方法等特色和创新。],"innovation")
    caption(5,[预期成果],[成果形式、宣传转化、预期学术价值和社会效益。],"outcomes")
    if blind {
      caption(6,[研究基础],[请填写不含作者、单位、项目名称和出版信息的匿名综述（300 字以内）。],"foundation-blind")
    }
    block(above:0pt,below:8pt,[#(if blind{7}else{6}). [#strong[参考文献]] 主要中外参考文献。])
    let b=doc("bibliography")
    if has(b){render-bib(b)}
  }
  set document(title:meta.title,author:authors.map(nm))
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show heading: set block(above:12pt,below:8pt,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): it=>context {
    let line=text.size + par.leading
    if it.placement==none{block(above:line,below:line,it)}
    else{set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  if blind {
    pg(45.6pt,45.6pt,65pt)[
      #centered(18pt,[全国教育科学规划项目论证活页],w:"bold")
      #v(12pt)
      #block(stroke:.5pt,inset:5pt,width:100%,txt(15pt,[项目名称：#meta.title]))
      #block(stroke:.5pt,inset:5pt,width:100%,centered(15pt,[预期研究成果]))
      #render-outcomes(false)
      #frame({
        block(above:0pt,below:12pt,txt(10.5pt,[本表与《申请书》表二内容一致，总字数不超过 7000 字。]))
        justify
      },w:490pt,min:292pt,flex:true)
      #block(above:9pt,txt(10.5pt,[说明：不得透露个人信息及其背景。项目名称须与《申请书》一致；申请人的前期成果不列入参考文献。]))
    ]
  }else{
    {
      set page(paper:"a4",margin:(left:45.1pt,right:38.85pt,top:54pt,bottom:107pt),background:mark)
      set par(leading:4pt,spacing:4pt)
      let categories=("national-key":"国家重点","national-general":"国家一般","national-youth":"国家青年","moe-key":"教育部重点","moe-youth":"教育部青年","doctoral":"博士生项目","special":"专项")
      let inst=if has(val("institution")){val("institution")}else{unit(applicant)}
      v(88pt)
      align(center,[#txt(26pt,[全国教育科学规划],w:"bold") #txt(24pt,[项目],w:"bold")])
      v(29.5pt)
      centered(24pt,[申请书],w:"bold")
      context {
        let tall=measure(txt(16pt,meta.title)).width > 272pt or measure(txt(16pt,inst)).width > 272pt
        v(if tall{72pt}else{108pt})
        let rows=(([项目类别],categories.at(val("project_category"),default:"")),([学科分类],val("discipline")),([项目名称],meta.title),([项目申请人],nm(applicant)),([责任单位],inst),([填表日期],val("fill_date")))
        pad(left:55.1pt,right:93.2pt,grid(columns:(86.7pt,1fr),row-gutter:if tall{12pt}else{21pt},align:left+horizon,
          ..rows.map(e=>(txt(16pt,e.at(0),w:"bold"),block(width:100%,inset:(bottom:6pt),stroke:(bottom:.75pt),txt(16pt,e.at(1))))).flatten()))
      }
      v(1fr)
      centered(16pt,[全国教育科学规划领导小组办公室制],w:"bold")
      v(10pt)
      centered(16pt,[2026 年 5 月])
    }
    {
      set page(paper:"a4",margin:(left:45.1pt,right:38.85pt,top:53.85pt,bottom:59.55pt),background:mark,
        footer:align(center,txt(9pt,context counter(page).display("1"),f:latin-serif)))
      let members=authors.slice(calc.min(authors.len(),1),calc.min(authors.len(),10))
      if members.len()>0 {
        title([项目组成员])
        set text(size:10.5pt,top-edge:10.5pt)
        table(columns:(16%,15%,17%,13%,22%,17%),align:left+horizon,stroke:.5pt,inset:6pt,
          table.header([姓名],[专业职务],[研究专长],[学位],[工作单位],[本人签字]),
          ..members.map(a=>(nm(a),a.at("position",default:""),a.at("specialization",default:""),a.at("degree",default:""),unit(a),[])).flatten())
        pagebreak(weak:true)
      }
      title([二、项目设计论证])
      pad(left:15.8pt,frame({
        block(above:0pt,below:12pt,txt(10.5pt,[本表参照以下提纲撰写，要求逻辑清晰、层次分明。]))
        justify
      },w:486pt,min:660pt,flex:true))
      pagebreak(weak:true)
      align(center,title([三、研究基础]))
      pad(left:15.8pt,right:28.4pt,frame({
        caption(1,[学术简历],[申请人的学术积累和贡献。],"cv")
        caption(2,[前期成果],[前期成果及与本研究的学术递进关系。],"earlier-work")
        caption(3,[承担项目],[项目名称、资助机构、资助金额、结项情况、起止时间等。],"past-grants")
        caption(4,[与已承担项目或博士论文的关系],[说明联系和区别。],"links-to-prior-work")
      },w:450pt,min:580pt))
      pagebreak(weak:true)
      align(center,title([四、预期研究成果]))
      render-outcomes(true)
    }
  }
}
