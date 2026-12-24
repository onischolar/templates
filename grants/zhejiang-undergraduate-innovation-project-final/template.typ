#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind;let raw(k)=meta.at(k,default:"")
  let get(k)={let s=raw(k);if s==none {""} else {s}}
  let pvt(k)=if blind {""} else {get(k)}
  let slot(k)=slots.at(k,default:[])
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:)).at("name",default:"")
  let title=if meta.title==none {""} else {meta.title}
  let split(s)=s.replace("｜","|").split("|")
  let val(k,i)=split(pvt(k)).at(i,default:"")
  let rows(k)=get(k).split("\n").filter(l=>l!="").map(split)
  let vrow(r,j)=r.at(j,default:"")
  let edge=.5pt
  let br()=pagebreak(weak:true)
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:64.5pt,top:72pt,bottom:68pt),header:none,footer:none)
  set text(font:zh-sans,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:19.2pt,spacing:19.2pt,justify:false)
  let wrap(s,w)=context {
    for m in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let a=m.text
      if a.match(regex("^[!-~]+$"))==none or measure(text(a)).width <= w {text(a)} else {
        let seg=""
        for c in a.clusters() {
          if seg!="" and measure(text(seg+c)).width > w {text(seg);linebreak();seg=c} else {seg+=c}
        }
        text(seg)
      }
    }
  }
  let heading(t)=block(sticky:true,width:100%,above:0pt,below:11pt,t)
  let centered(t,size:12pt,b:false)=block(above:0pt,below:0pt,width:100%,align(center,text(size:size,weight:if b {"bold"} else {"regular"},t)))
  let boxframe(t,w:446.4pt,h:0pt,hold:false)=context {
    let hh=measure(block(width:w - 11pt,t)).height
    pad(left:-5.4pt,block(width:w,inset:5.5pt,stroke:edge,above:0pt,below:0pt,breakable:not hold,
       {t;if hh < h - 11pt {v(h - 11pt - hh)}}))
  }
  let category=get("project_type")
  let named-type=(innovation:"创新训练项目",training:"创业训练项目",practice:"创业实践项目").at(category,default:"")
  let teamrows=rows("team")
  let adviser=if blind {()} else {rows("adviser")}
  let advisers=adviser.map(r=>vrow(r,0)).filter(s=>s!="").join("、")
  let cover(f)={
    v(7pt)
    text(weight:"bold")[项目编号：#(if pvt("project_code")=="" {box(width:37.6pt,height:14pt,baseline:-2.4pt,place(bottom+left,dx:.1pt,dy:3pt,line(length:37.6pt,stroke:.6pt)))} else {underline(pvt("project_code"))})]
    v(39.1pt*f)
    block(width:414.9pt,above:0pt,below:0pt,image("school-mark.png",width:414.9pt))
    v(56pt*f);block(width:414.9pt,above:0pt,below:0pt,align(center,text(font:zh-sans,size:24pt)[省级大学生创新创业训练计划项目]))
    v(26pt*f);block(width:414.9pt,above:0pt,below:0pt,align(center,text(font:zh-sans,size:26pt)[结题报告]))
    v(62pt*f)
    pad(left:66pt,{
      set text(size:15pt)
      let c=if people.len()>1 {people.slice(1).map(a=>a.name).join("、")} else {""}
      for (name,value) in (([项目名称：],title),([项目类型：],named-type),([项目负责人：],lead),
        ([所属学院：],pvt("college")),([项目组成员：],c),([指导教师：],advisers)) {
        grid(columns:(95pt,254pt),if value=="" {[#name#box(width:3.3pt,height:8pt,stroke:(bottom:.8pt))]} else {name},wrap(value,247pt))
        v(24pt*f)
      }
    })
  }
  context {
    let fit(lo:0.0,hi:1.0,n:9)={
      let mid=(lo+hi)/2
      if n==0 {lo} else if measure(block(width:440pt,cover(mid))).height < 699pt {fit(lo:mid,hi:hi,n:n - 1)} else {fit(lo:lo,hi:mid,n:n - 1)}
    }
    cover(fit())
  }
  let cell(t,h,al:center)=grid(columns:(0pt,1fr),align:al+horizon,box(height:h),t)
  let ticks(k,label)=[#(if category==k {[☑]} else {[□]})#label]
  let grid-top = {
    set par(leading:7.75pt,spacing:7.75pt)
    let cs=(86.4pt,68.6pt,70.4pt,78.8pt,84.6pt,57.6pt)
    table(columns:cs,inset:4pt,stroke:edge,align:center+horizon,
      cell([项目名称],23.7pt),table.cell(colspan:5,wrap(title,348pt)),
      cell([项目类型],54.9pt),table.cell(colspan:3,align:left+horizon,[#ticks("innovation",[创新训练项目])　#ticks("training",[创业训练项目])#linebreak()#ticks("practice",[创业实践项目])]),
      [资助经费（元）],wrap(val("amounts",0),47.5pt),
      cell([项目成果形式],23.7pt),table.cell(colspan:5,wrap(get("outcome_form"),348pt)),
      cell([项目负责人],23.7pt),wrap(lead,60.6pt),[学　号],wrap(val("lead_info",0),70.8pt),[联系电话],wrap(val("lead_info",1),47.5pt))
    let ac=(86.4pt,95.4pt,95.3pt,95.4pt,73.9pt)
    table(columns:ac,inset:4pt,stroke:edge,align:center+horizon,
      table.header(repeat:true,[指导教师],cell([姓名],22.3pt),[职称],[研究方向],[联系电话]),
      ..range(calc.max(1,adviser.len())).map(i=>{
        let r=adviser.at(i,default:())
        (cell([],22.3pt),..range(4).map(j=>wrap(vrow(r,j),ac.at(j+1) - 8pt)))
      }).flatten())
  }
  br();v(197.6pt);pad(left:-5.4pt,grid-top)
  let mem-grid={
    set par(leading:7.75pt,spacing:7.75pt)
    let mc=(86.4pt,67.6pt,85.4pt,103.4pt,103.6pt)
    table(columns:mc,inset:4pt,stroke:edge,align:center+horizon,
      table.header(repeat:true,[项目组成员#linebreak()（含负责人）],cell([姓　名],22.3pt),[学　号],[所在学院],[承担工作]),
      ..range(calc.max(5,people.len(),teamrows.len())).map(i=>{
        let r=teamrows.at(i,default:());let per=people.at(i,default:(:))
        (cell([],20.7pt),wrap(per.at("name",default:""),59.6pt),wrap(if blind {""} else {vrow(r,0)},77.4pt),
          wrap(if blind {""} else {vrow(r,1)},95.4pt),wrap(vrow(r,2),95.6pt))
      }).flatten())
  }
  context {
    let fits=measure(block(width:446.4pt,mem-grid)).height < 520pt
    pad(left:-5.4pt,block(breakable:not fits, above:0pt,below:0pt,mem-grid))
  }
  let records(k,heads,ws,n:1,rh:24pt,hh:25.85pt,hide:(),lead:(),group:false)={
    set par(leading:5pt,spacing:5pt)
    let rr=rows(k)
    table(columns:ws,inset:3pt,stroke:edge,align:center+horizon,
      table.header(repeat:true,..(if group { (..heads.slice(0,4).map(q=>table.cell(rowspan:2,cell(q,hh - 8pt))),table.cell(colspan:5,[论文类别（打√）]),..heads.slice(4)) } else { heads.enumerate().map(((j,q))=>if j==0 {cell(q,hh - 6pt)} else {q}) })),
      ..range(calc.max(n,rr.len())).map(i=>{
        let r=rr.at(i,default:())
        range(heads.len()).map(j=>{
          let ss=if blind and j in hide {""} else {vrow(r,j)}
          let x=if j in lead {align(left,wrap(ss,ws.at(j) - 8pt))} else {wrap(ss,ws.at(j) - 8pt)}
          if j==0 {cell(x,rh - 6pt)} else {x}
        })
      }).flatten())
  }
  br()
  boxframe({
    heading([一、项目研究内容、实施过程或技术路线以及完成情况])
    slot("body")
  },h:344.3pt)
  boxframe({
    heading([二、项目研究成果（发表的论文、申请的专利、学科竞赛获奖等）])
    centered([完成论文登记表],b:true);v(14pt)
    records("papers",([作者],[论文名称],[刊物名称、年#linebreak()卷期页或论#linebreak()文集名称、出#linebreak()版社、页],[论文被#linebreak()引用情况#linebreak()或三大#linebreak()索引收录#linebreak()情况],
      [国外刊物],[国内刊物],[学术会议论文国外],[学术会议论文国内],[其他刊物]),
      (48pt,115pt,87.6pt,48pt,23pt,23pt,23pt,23pt,38.4pt),n:5,hh:76pt,rh:22.35pt,hide:(0,),group:true)
  })
  br()
  boxframe({
    centered([完成论著及其它成果登记表],b:true);v(12pt)
    records("awards",([获奖成果名称],[完成者],[授奖单位],[奖励名称],[等级],[日期]),(118pt,70.8pt,58.9pt,82.7pt,52.3pt,52.7pt),hide:(1,))
    records("patents",([专利名称],[申请人或专利权人],[发明人],[申请号或授权号专利],[申请日],[授权日]),(118pt,70.8pt,58.9pt,82.7pt,52.3pt,52.7pt),hide:(1,2))
    records("books",([论著名称],[主要作者],[出版时间],[字数（万字）],[出版社]),(118pt,70.8pt,58.9pt,53.7pt,132pt),hide:(1,))
    records("outreach",([推广成果名称],[应用单位],[社会效益]),(118pt,129.7pt,186.3pt))
    records("appraisal",([评议、鉴定成果名称],[评议、鉴定单位],[评议、鉴定日期]),(118pt,129.7pt,186.3pt))
    v(12pt);centered([项目实现经济效益和知识产权情况],b:true);v(8pt)
    {
      set par(leading:5pt,spacing:5pt)
      let st=split(get("statistics"))
      let item(i)=wrap(vrow(st,i),69pt)
      table(columns:(56.4pt,132.5pt,73.8pt,99pt,73.7pt),stroke:edge,inset:4pt,align:center+horizon,
        cell([经济效益],42pt),[年产值（万元）],item(0),[年利税（万元）],item(1),
        table.cell(rowspan:5,[知识产权]),table.cell(colspan:4,cell([著作类],17pt)),
        [科技论文（篇）],item(2),[科技著作（种）],item(3),
        table.cell(colspan:4,cell([专利类（件）],17pt)),
        [专利申请受理],item(4),[发明专利数],item(5),
        table.cell(colspan:2,cell([其他类（实物、模型等）],36pt)),table.cell(colspan:2,item(6)))
    }
    records("competition",([获奖情况],[竞赛名称],[竞赛级别],[主办单位],[获奖等次],[获奖人],[获奖时间]),
      (56.4pt,88.7pt,61.9pt,61.8pt,61.9pt,49.4pt,58.3pt),hh:42pt,rh:37pt,hide:(5,))
  })
  br()
  boxframe({heading([三、项目研究的创新点与特色]);slot("innovation")},h:218.3pt)
  boxframe({heading([四、实物作品或项目实施过程的图片（3～5 张，jpg 格式）]);slot("pictures")},h:279.9pt)
  boxframe({
    heading([五、项目经费决算（购置实验材料、试剂、药品、加工测试、发表论文、资料、复印、调研等开支，请如实填写）])
    {
      set par(leading:8pt,spacing:8pt)
      let cs=(86.6pt,86.6pt,86.6pt,86.6pt,86.6pt)
      let rr=if blind {()} else {rows("expenses")}
      table(columns:cs,stroke:edge,inset:4pt,align:center+horizon,
        table.header(repeat:true,cell([序号],23.7pt),[费用名称],[支出金额],[支出时间],[备 注]),
        ..range(calc.max(10,rr.len())).map(i=>{
          let r=rr.at(i,default:())
          (cell(str(i+1),23.7pt),..range(4).map(j=>wrap(vrow(r,j),78.6pt)))
        }).flatten(),cell([资助经费],23.7pt),table.cell(colspan:2,wrap(val("amounts",0),164pt)),[结余],wrap(val("amounts",1),78.6pt))
    }
    if not blind {
      v(14pt);block(sticky:true,align(center)[负责人（签名）：　　　　　　　　指导教师（签名）：])
    }
  })
  if not blind {
    br()
    boxframe({
      heading([六、项目组承诺书])
      centered([承诺书],size:15pt);v(11pt)
      for s in (
        [1、本申请书中所填写的各栏目内容真实、准确。],
        [2、提供验收的技术文件和资料真实、可靠，技术（或理论）成果事实存在。],
        [3、提供验收的实物（样品）与所提供鉴定的技术文件和资料一致，并事实存在。],
        [4、本项目的知识产权或商业秘密明晰完整，未剽窃他人成果、未侵犯他人的知识产权或商业秘密。],
        [若发生与上述承诺相违背的事实，由本项目组承担全部法律责任。],
      ) {block(width:100%,above:0pt,below:16pt,pad(left:24pt,s))}
      v(30pt);[项目组全体成员（签字）：]
    },h:365pt,hold:true)
    boxframe({
      heading([七、指导教师意见]);v(230pt)
      align(right)[指导教师签名：　　　　　#parbreak()年　　月　　日]
    },h:363.2pt,hold:true)
    br()
    boxframe({
      heading([八、学院评审专家组对项目完成质量、学术水平、结题答辩情况的具体评价]);v(101pt)
      pad(left:72pt,[组长（签字）：#parbreak()专家组成员（签字）：])
      align(right)[年　　月　　日]
    },h:238pt,hold:true)
    boxframe({
      heading([九、学院审核意见]);v(90pt)
      align(right)[学院分管领导（签章）：　　　　#parbreak()年　　月　　日]
    },h:187pt,hold:true)
    boxframe({
      heading([十、学校审核意见]);v(123pt)
      align(right)[年　　月　　日]
    },h:193pt,hold:true)
  }
  br();heading(text(size:14pt,weight:"bold",fill:rgb("#ff0000"))[附件：])
  centered([项目结题成果材料],size:16pt,b:true);v(12pt)
  boxframe({
    [1、提供论文或论著的封面、目录页。];parbreak()
    [2、提供研究成果证明材料的复印件，如：照片、证明书、奖励证书、专利证书等。装订顺序须与研究成果目录中的排序一致。];parbreak()
    [3、研究者认为有必要提供的其它证明材料。];parbreak()
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {render-bib(slots.bibliography)}
    slot("appendix")
  },w:426.1pt,h:622.5pt)
}
