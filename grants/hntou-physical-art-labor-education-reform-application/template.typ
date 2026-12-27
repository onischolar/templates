
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let aa=if blind{()}else{meta.at("authors",default:())}
  let users=aa.slice(0,calc.min(5,aa.len()))
  let lead=users.at(0,default:(:))
  let peers=users.slice(calc.min(1,users.len()))
  let name(a)=a.at("name",default:"")
  let dept(a)=a.at("affiliation_list",default:()).map(e=>e.name).dedup().join("；")
  let email=lead.at("email",default:"")
  let val(k)={let x=meta.at(k,default:"");if x==none{""}else{str(x)}}
  let pv(k)=if blind{""}else{val(k)}
  let is-practice=val("project_kind")=="practice"
  let slot(k)=slots.at(k,default:[])
  let tx(c,n:14pt,font:zh-fangsong,b:false)=text(c,font:font,lang:"zh",size:n,top-edge:n,bottom-edge:0pt,weight:if b{"bold"}else{"regular"})
  let title(s)=block(sticky:true,above:12pt,below:12pt,tx(s,n:14pt,font:zh-fangsong,b:true))
  let frame(s,x,min:0pt)={
    title(s)
    block(width:100%,stroke:.6pt,above:0pt,below:0pt,breakable:true,inset:(x:10pt,y:10pt),{
      if min > 0pt{context{let ht=measure(block(width:424pt,x)).height;x;if ht < min{v(min - ht)}}}else{x}
    })
  }
  let check(on)=box(width:8pt,height:8pt,stroke:.6pt,if on{place(top+left,polygon((1pt,4pt),(2pt,3.5pt),(3.5pt,5.5pt),(7pt,1pt),(7.6pt,1.5pt),(3.7pt,7pt),fill:black))})
  let kv(k,x)=grid(columns:(94pt,1fr),align:left+horizon,tx(k,n:15pt,b:true),block(width:100%,stroke:(bottom:.65pt),inset:(bottom:1.5pt),tx(if x==""{[ ]}else{x},n:15pt)))
  let a=pv("applicant_data").split("｜")
  let d=pv("peer_data").split("；").map(s=>s.split("｜"))
  let budget=val("budget_rows").split("；").map(s=>s.split("｜"))
  let amount=if val("amount")==""{"10000"}else{val("amount")}
  set document(title:meta.title,author:users.map(name))
  set page(paper:"a4",margin:(left:76pt,right:75.4pt,top:104.9pt,bottom:85.65pt),
    footer-descent:18%,footer:context align(left,tx([— #counter(page).get().first() —],n:14pt,font:zh-serif)))
  set text(font:zh-fangsong,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  show figure:set block(above:22pt,below:22pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:.55pt,inset:(x:5pt,y:6pt))
  let cover(gap)={
    set par(leading:6pt,spacing:6pt,justify:false)
    v(55pt)
    align(center,tx([海南热带海洋学院],n:22pt,b:true))
    v(0pt)
    align(center,tx([体美劳教育教学改革研究与实践],n:22pt,b:true))
    v(0pt)
    align(center,tx([项目申报书],n:22pt,b:true))
    v(gap)
    pad(left:43pt,right:24pt,{
      tx([*项目类别：*　教学改革类#check(not is-practice)　实践研究类#check(is-practice)],n:15pt)
      v(17pt)
      kv([项目名称：],meta.title)
      v(17pt)
      kv([项目负责人：],name(lead))
      v(17pt)
      kv([联系电话：],pv("phone"))
      v(17pt)
      kv([电子邮箱：],email)
      v(17pt)
      kv([所在学院：],dept(lead)+[　　（盖 章）])
      v(17pt)
      kv([申请日期：],if pv("date")==""{[　　年　　月　　日]}else{pv("date")})
    })
    v(79pt)
    align(center,tx([教务处],n:14pt))
    v(8pt)
    align(center,tx([2026 年制],n:14pt))
  }
  context{
    let ht=measure(block(width:100%,above:0pt,below:0pt,cover(106pt)),width:443.9pt).height
    cover(calc.max(20pt,106pt - calc.max(0pt,ht - 646pt)))
  }
  pagebreak()
  title([一、基本信息])
  {
    set text(size:12pt,top-edge:12pt)
    table(columns:(77pt,1fr,67pt,1fr,54pt,1fr),align:left+horizon,
      [项目名称],table.cell(colspan:5,meta.title),
      [申请人],name(lead),[出生年月],a.at(0,default:""),[性别],a.at(1,default:""),
      [民族],a.at(2,default:""),[最高学历],a.at(3,default:""),[职称],a.at(4,default:""),
      [所在单位],dept(lead),[职务],a.at(5,default:""),[手机],pv("phone"),
      [E-MAIL],table.cell(colspan:5,email))
    if not blind{
      for (k,x) in (([项目负责人主要教学工作简历],slot("teaching-cv")),([项目负责人主要教育教学研究领域及成果],slot("research-cv"))){
        table(columns:(77pt,1fr),align:left+horizon,k,block(width:100%,height:auto,{x;if x==[]{v(60pt)}}))
      }
      table(columns:(33pt,63pt,102pt,60pt,1fr,50pt),align:center+horizon,inset:(x:4pt,y:5pt),
        table.header([序号],[姓名],[所在部门],[职称],[承担任务],[签名（手签）]),
        ..range(calc.max(5,peers.len())).map(i=>{
          let u=peers.at(i,default:(:))
          let r=d.at(i,default:())
          (str(i+1),name(u),dept(u),r.at(0,default:""),r.at(1,default:""),[])
        }).flatten())
    }
  }
  frame([二、项目简介及拟主要解决的教学问题（包括已有研究和实践基础）],slot("project-summary"),min:120pt)
  frame([三、项目拟解决教学问题的方法],slots.body,min:140pt)
  frame([四、项目的创新点],slot("innovation"),min:105pt)
  frame([五、项目的进度安排（2 年内）],slot("schedule"),min:105pt)
  frame([六、人才培养的预期效果],slot("education-effects"),min:105pt)
  title([七、项目的成果形式])
  block(width:100%,breakable:true,stroke:.6pt,inset:10pt,{
    [1. 教改研究与实施总结报告（必备）]
    if is-practice{[2. 项目实施方案、项目成果及佐证材料。]}else{[2. 与研究内容相关教研论文 1 篇。]}
    slot("deliverables")
  })
  title([八、经费预算])
  block(sticky:true,below:6pt,[项目负责人须根据项目建设的实际需要编制预算（资助经费不能用于购置设备），并严格执行预算。])
  table(columns:(1.5fr,65pt,1.35fr),align:center+horizon,
    table.header([支出科目],[金额（元）],[测算依据及主要用途]),
    ..([差旅费/会议费/合作与交流费],[出版/文献/信息传播/知识产权事务费],[印刷费],[资料费],[耗材费],[…],[合计]).enumerate().map(((i,k))=>{
      let r=budget.at(i,default:())
      (k,r.at(0,default:if i==6{amount}else{""}),r.at(1,default:""))
    }).flatten())
  if not blind {
    block(breakable:false,{
      title([项目负责人承诺])
      [本人将按照学校有关规定，规范使用项目经费，按时完成项目申请书所列的各项研究与建设工作，提交教改研究成果。]
      v(20pt)
      align(right,[项目负责人（签字）：　　　　　　　　])
      align(right,[　　　　年　　　月　　　日　　　　　])
    })
  }
  let bib=slot("bibliography")
  if bib not in (none,[],[ ]){
    set par(first-line-indent:0pt)
    slots.at("bib_manual", default: none)
    let refs=slots.at("bib_entries",default:())
    context if refs.len()>0{
      let width=calc.max(..refs.map(e=>measure(if e.label==none{[]}else{e.label}).width))
      for e in refs{
        let body=if e.target==none{par(e.body)}else{[#par(e.body)#label(e.target)]}
        let entry=grid(columns:(width,1fr),column-gutter:.5em,row-gutter:par.spacing,e.label,body)
        block(width:100%,above:0pt,below:par.spacing,breakable:measure(entry,width:443.6pt).height>140mm,entry)
      }
    }
  }
}
