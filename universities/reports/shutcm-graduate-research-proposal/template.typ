#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let pg=(paper:"a4",margin:(x:89.9pt,top:72pt,bottom:72pt),header:none,footer-descent:5%)
  let folio=context align(center,text(counter(page).display(),font:latin-serif,size:9pt))
  set document(title:meta.title,author:authors)
  set page(..pg,footer:folio)
  set text(font:(..zh-serif,..latin-serif),lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:10.5pt)
  show heading: it=>block(above:8pt,below:6pt,sticky:true,it)
  let linefield(c)=block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),stroke:(bottom:.55pt),c)
  let checkbox(k,x)=[#{if g(k)==x{"☑"}else{"□"}}#x]
  let sig(label)=[#label：　　　　　　年　　月　　日]
  if not blind{
    page(..pg,footer:folio,{
      set par(justify:false)
      v(106pt)
      align(center,text([上海中医药大学攻读硕士、博士学位论文课题],size:18pt,font:zh-sans,weight:"bold"))
      v(61pt)
      align(center,text([开 题 报 告 书],size:26pt,font:zh-sans,weight:"bold"))
      v(1fr)
      pad(x:42pt,{
        set text(size:15pt)
        let paired(a,b,c,d)=grid(columns:(81pt,1.75fr,41pt,1fr),column-gutter:5pt,align:left+top,a,linefield(b),c,linefield(d))
        let whole(a,b)=grid(columns:(95pt,1fr),column-gutter:5pt,align:left+top,a,linefield(b))
        stack(dir:ttb,spacing:12pt,
          whole([课 题 名 称],meta.title),whole([所 属 单 位],g("unit")),
          paired([研究生姓名],authors.join("、"),[学 号],g("student_id")),
          paired([导 师 姓 名],g("advisor"),[职 称],g("advisor_rank")),
          whole([课题起止时间],g("study_dates")),whole([申请开题时间],g("proposal_date")),
          [　是否申请保密　#checkbox("secrecy","是")　#checkbox("secrecy","否")])
      })
      v(23pt)
      align(center,text(if g("filed_date")==""{[　年　月　日填写]}else{[#g("filed_date") 填写]},size:12pt))
      v(18pt)
    })
  }
  let noteitems=(
    "本表由研究生与课题导师共同协商填写，内容应简明扼要。",
    "起止时间填写课题总周期，精确至月份。",
    "立项依据阐述科学意义、应用前景，并提出科学假说或目标。",
    "研究目标明确课题总体目标。",
    "研究内容涵盖实现目标所需工作。",
    "关键科学问题突出研究难点和核心。",
    "研究方案详述研究设计、方法步骤、数据处理和统计分析。",
    "可行性从技术、设备、人员和经费等方面分析。",
    "创新之处阐明研究思路和方法的独特价值。",
    "预期结果说明理论与实践成果。",
    "研究基础说明已有成果、数据及相关积累。",
    "工作条件列出现有和欠缺条件以及解决途径。",
    "经费预算分项列明内容、数量、单价和总价。",
    "分阶段进度按学期写明工作指标、内容与时限。",
    "意见及签名用黑色水笔手工填写。",
    "双面打印，左侧装订。",
  )
  if not blind{
    page(..pg,footer:folio,{
      align(center,text([填 表 说 明],size:15pt,weight:"bold"));v(11pt)
      enum(spacing:11pt,..noteitems)
    })
  }
  let panel(label,body,min)=block(width:100%,breakable:true,stroke:.55pt,
    above:0pt,below:0pt,inset:(x:6pt,y:8pt),{
      block(sticky:true,above:0pt,below:10pt,{set par(leading:20.7pt,spacing:20.7pt);label})
      body
      if body==[]{v(min)}
    })
  panel([立项依据（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；或结合国民经济和社会发展中迫切需要解决的关键问题来论述其应用前景。并基于前期背景，提出科学假说或研究目标）：],s("rationale"),237pt)
  panel([主要研究目标、研究内容、拟解决的关键科学问题、拟采取的研究方案（包括研究方法、技术路线、实验手段、关键技术等说明）、可行性分析、创新之处、预期结果：],{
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
    if "appendix" in slots{v(12pt);render-appendix(slots.appendix)}
  },177pt)
  pagebreak(weak:true)
  panel([研究基础（与本课题相关的研究工作积累）：],s("foundation"),238pt)
  panel([工作条件（已具备的条件、条件缺口及拟解决的途径）：],s("facilities"),300pt)
  pagebreak(weak:true)
  panel([按学期分阶段研究进度指标：],s("schedule"),268pt)
  panel([经费预算：],s("budget"),294pt)
  pagebreak(weak:true)
  panel([协作的单位及具体分工：],s("collaboration"),207pt)
  panel([参考文献：],if slots.bibliography not in (none,[]){render-bib(slots.bibliography)}else{[]},325pt)
  if not blind{
    pagebreak(weak:true)
    panel([导师意见：],{[（是否完成并通过专业培养方案规定的课程学习及考核、是否同意开题）];v(14pt);s("advisor-opinion");v(160pt);align(right,sig("签名"))},0pt)
    panel([系、部、院、所意见：],{[部门已审核，该学生修完培养计划中规定课程。　#checkbox("courses_passed","是")　#checkbox("courses_passed","否")];v(14pt);s("department-opinion");v(146pt);align(right,sig("负责人签名"))},0pt)
    pagebreak(weak:true)
    let members=g("committee").split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
    table(columns:(53pt,1fr,1fr,1.3fr),rows:30pt,align:center+horizon,inset:5pt,stroke:.55pt,
      table.cell(rowspan:calc.max(6,members.len()+1))[开题报告评审委员会组成],
      [姓名],[职称],[单位],
      ..range(calc.max(5,members.len())).map(i=>{
        let row=members.at(i,default:())
        (row.at(0,default:[]),row.at(1,default:[]),row.at(2,default:[]))
      }).flatten())
    panel([开题评议意见（开题报告评审委员会评议意见）：],{s("panel-opinion");v(225pt);align(right,sig("主任委员签名"))},0pt)
  }
}
