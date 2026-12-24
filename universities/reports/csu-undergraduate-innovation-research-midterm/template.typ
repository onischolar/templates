#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let instructions = ("1.请按表格要求如实填写，可根据需要加页，要求层次分明,内容准确；项目执行过程中的进展或研究成果、计划调整情况等，须在报告中如实反映；部分探索性研究内容，虽经过努力，也可能没获得理想结果或甚至失败，如有这种情况，也请在报告中实事求是地反映出来，说明工作状况和发展态势。",
 "2.项目负责人所在学院组织专家初审，学院审核意见建议为：项目进展良好、项目进展顺利、项目进展迟缓或终止项目。",
 "3.项目负责人所在学院初审项目后，统一将中期检查报告（阶段性成果证明材料附在各自报告后面）签字、学院盖章的扫描件上传至中南大学就业创业大平台-大创项目系统。",
 "4.学校组织专家审核项目中期检查情况，中期检查结果为：优秀、良好、合格、建议约谈和不合格。中期检查不合格的项目，终止经费资助。",)
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let get(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(r,i)=r.at(i,default:"")
  let val(s,i)=at(split(s),i)
  let rows(s)=s.split("\n").filter(s=>s!="").map(split)
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:))
  let dept(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let unit=if pv("school")=="" {dept(lead)} else {pv("school")}
  let slot(k)=slots.at(k,default:[])
  let br()=pagebreak(weak:true)
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let td(n,z)=table.cell(colspan:n,z)
  let ck(v,current)=if v==current {[☑]} else {[□]}
  let h(s)=block(above:0pt,below:5pt,text(font:zh-sans,size:12pt,s))
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt)
  set page(paper:"a4",margin:(left:76pt,right:74pt,top:72pt,bottom:61pt),footer:context {
    if counter(page).get().first()>1 {align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1")))}
  })
  let w(s,width)=context {
    for q in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=q.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}}
        text(a)
      }
    }
  }
  let small(k)=get(k)
  let cv(f)={
    place(top+left,dx:14pt,dy:-17.7pt,line(stroke:.6pt,length:415pt))
    pad(left:14pt,text(font:zh-fangsong,size:14pt)[附件 2：])
    v(40pt*f)
    align(center,text(font:zh-fangsong,size:18pt)[中南大学大学生创新类项目]);v(34pt*f)
    align(center,text(font:zh-sans,size:22pt)[中期检查报告]);v(60pt*f)
    pad(left:66.5pt,right:23pt,{
      set text(font:zh-fangsong,size:14pt)
      [#text(font:zh-sans,size:15pt)[项目类型：]　创新训练#ck("training",small("kind"))　校企合作创新#ck("industry",small("kind"))#linebreak()　　　　 刘业翔创新#ck("liu",small("kind"))　创新培育#ck("seed",small("kind"))]
      linebreak();[　#text(font:zh-sans,size:15pt)[项目级别：] 国家级（省级）#ck("national",small("level")) 省级#ck("provincial",small("level")) 校级#ck("school",small("level"))]
      linebreak();[　　（请在□中划“√”）];linebreak()
      [#text(font:zh-sans,size:15pt)[项目类别：]　一般项目#ck("general",small("classification"))　重点支持领域项目#ck("key",small("classification"))]
      v(9pt*f)
      set text(font:zh-sans,size:15pt)
      for (a,b,c) in (([项目名称：],meta.title,[]),([项目编号：],pv("code"),[（见附件1）]),([项目负责人：],lead.at("name",default:""),[]),([负责人所在学院：],unit,[]),([项目成员：],people.slice(calc.min(1,people.len())).map(x=>x.name).join("、"),[]),([指导教师：],pv("teacher"),[]),([执行年限：],get("duration"),[]),([填表日期：],pv("submitted"),[])) {
        grid(columns:(123pt,1fr),align:left+bottom,a,block(width:100%,above:0pt,below:0pt,stroke:(bottom:.55pt),inset:(bottom:2pt),{if b=="" and c==[] {box(height:15pt)} else {w(b,223pt);c}}))
        v(4pt*f)
      }
    })
    v(78pt*f);align(center,text(font:zh-fangsong,size:18pt)[中南大学创新创业学院])
  }
  context {
    let t=calc.max(0pt,measure(block(width:225pt,text(size:15pt,meta.title))).height - 23pt)
    let f=calc.max(0pt,measure(block(width:225pt,text(size:15pt,people.slice(calc.min(1,people.len())).map(x=>x.name).join("、")))).height - 23pt)
    let calcfit(a:0.0,b:1.0,n:9)={let k=(a+b)/2;if n==0 {a} else if measure(block(width:445pt,cv(k))).height < 682pt - calc.min(t+f,113pt) {calcfit(a:k,b:b,n:n - 1)} else {calcfit(a:a,b:k,n:n - 1)}}
    cv(calcfit())
  }
  br();v(53pt);align(center,text(font:zh-sans,size:18pt)[填　写　说　明]);v(38pt)
  pad(left:12pt,right:12pt,{
    set text(font:zh-fangsong,size:14pt);set par(leading:10pt,spacing:10pt)
    for v in instructions {text(v);parbreak()}
  })
  br();[请按照下列提纲填报（可根据需要另加页）];v(8pt);h([一、基本情况])
  let date=get("started");let ct=pv("contact")
  table(columns:(88pt,132pt,79pt,146pt),inset:(x:4pt,top:4pt,bottom:6.7pt),stroke:.55pt,align:center+horizon,
    lc(23pt,[项目名称]),td(3,w(meta.title,344pt)),
    lc(23pt,[项目编号]),w(pv("code"),123pt),[立项时间],if date=="" {[年　　月]} else {[#w(val(date,0),80pt) 年　#w(val(date,1),39pt) 月]},
    lc(23pt,[负责人]),w(lead.at("name",default:""),123pt),[手机号],w(val(ct,0),137pt),
    lc(23pt,[负责人邮箱]),td(3,w(val(ct,1),344pt)))
  let tm=rows(pv("team_fields"));let dims=(35pt,39pt,58pt,63pt,61pt,57pt,66pt,66pt)
  table(columns:dims,inset:(x:4pt,top:4pt,bottom:6.7pt),stroke:.55pt,align:center+horizon,
    table.header(repeat:true,[项目主要研究人员],..([序号],[姓名],[学号],[专业班级],[所在学院],[项目分工],[本人签名]).map(x=>lc(30pt,x))),
    ..range(if people.len()==0 {5} else {people.len()}).map(i=>{
      let a=people.at(i,default:(:));let z=tm.at(i,default:());let v=(str(i+1),a.at("name",default:""),at(z,0),at(z,1),if at(z,2)=="" {dept(a)} else {at(z,2)},at(z,3),"")
      ([],..v.enumerate().map(((j,s))=>table.cell(breakable:false,if j==0 {lc(23pt,w(s,dims.at(j+1) - 8pt))} else {w(s,dims.at(j+1) - 8pt)})))
    }).flatten())
  let list(s,n)={
    let r=s.split("\n").filter(v=>v!="")
    let m=calc.max(r.len(),n)
    for i in range(m) {
      block(width:100%,above:0pt,below:0pt,inset:(top:3pt,bottom:3pt),stroke:if i==m - 1 {none} else {(bottom:.45pt)},
        grid(columns:(0pt,1fr),align:left+horizon,box(height:23pt),[#str(i+1). #w(at(r,i),350pt)]))
    }
  }
  let a=get("practice")
  table(columns:(77pt,368pt),inset:(x:5pt,top:5pt,bottom:7pt),stroke:.55pt,align:center+horizon,
    [参与假期读书、实践调研、自主训练等情况],table.cell(align:left,list(get("reading"),3)),
    [参加学科竞赛情况（校级及以上级别）],table.cell(align:left,list(get("discipline"),3)),
    [参加中国国际大学生创新大赛、“青年红色筑梦之旅”活动情况],table.cell(align:left,list(get("national_activity"),2)),
    [参加其它创新创业比赛情况（校级及以上级别）],table.cell(align:left,list(get("other_contest"),4)),
    [参与相关训练或实践情况],table.cell(inset:0pt,align:left,table(
      columns:(161pt,207pt),stroke:.45pt,inset:(x:4pt,top:4pt,bottom:6.7pt),align:left+horizon,
      td(1,[校外：]),td(1,[校内：]),
      ..([创客空间],[实验室],[科研平台],[其他]).enumerate().map(((i,k))=>{
        let j=if i==0 {0} else {i+4}
        (lc(22pt,[#str(i+1). #w(val(a,j),145pt)]),[#str(i+1). #k：#w(val(a,i+1),190pt)])
      }).flatten())),
    [发表论文/获得专利情况（须标注大创项目支持）],table.cell(align:left,list(pv("publication"),4)))
  let area(k,p,z,n,start:true)={
    if start {br()} else {v(13pt)};h(k)
    block(width:445pt,above:0pt,below:0pt,stroke:.55pt,inset:7pt,breakable:true,context {
      let c=if measure(block(width:431pt,z)).height < 1pt {p} else {z}
      c;let h=measure(block(width:431pt,c)).height;let target=if start {n} else {calc.min(n,calc.max(0pt,756pt - here().position().y))};if h < target {let k=calc.floor((target - h)/24pt);for i in range(k){block(height:24pt,width:100%,above:0pt,below:0pt,breakable:false)};v(target - h - k*24pt)}
    })
  }
  let body={slot("body");if slots.bibliography not in (none,[],[ ]) {render-bib(slots.bibliography)}}
  area([二、项目实施情况],[内容提示：（项目执行的进展情况，取得了哪些成绩，是否达到了预期效果，以及在项目的开展过程中还存在哪些问题，附已取得的阶段性成果证明材料复印件）（1500 字左右）。],body,428pt,start:false)
  if not blind {
    br();h([三、经费使用明细情况]);let f=pv("funds")
    let budget=([项目获批总经费（元）],[已使用项目研究经费（元）],[已报销金额（元）],[未报销金额（元）])
    table(columns:(139pt,84pt,137pt,85pt),inset:(x:4pt,top:4pt,bottom:6.7pt),stroke:.55pt,align:center+horizon,
      ..budget.enumerate().map(((i,x))=>(lc(25pt,x),w(val(f,i),75pt))).flatten())
    let r=rows(pv("expenses"))
    let kinds=([论文版面费],[专利申请费],[调研、差旅费],[打印、复印费],[资料费],[试剂等耗材费],[元器件、软硬件测试、小型硬件购置费],[其他])
    table(columns:(123pt,117pt,72pt,133pt),inset:(x:4pt,top:4pt,bottom:6.7pt),stroke:.55pt,align:center+horizon,
      table.header(repeat:true,[名目],[用途],[金额（元）],[备注]),
      ..kinds.enumerate().map(((i,x))=>{let row=r.at(i,default:());(lc(25pt,x),w(at(row,0),108pt),w(at(row,1),63pt),w(at(row,2),124pt))}).flatten(),
      table.cell(colspan:4,align:left+top,block(width:100%,above:0pt,below:0pt,{[下阶段经费安排计划：];parbreak();w(pv("fund_plan"),430pt);v(58pt)})),
      table.cell(colspan:4,align:left,block(width:100%,breakable:false,{
        [是否存在专项资金使用困难需上交学校统筹使用的情况：是#ck("yes",get("return_funds"))否#ck("no",get("return_funds"))（请在□中划“√”）。本项目团队郑重承诺严格遵照学校相关财务制度报销使用项目经费。]
        v(18pt);align(right)[项目负责人签名：　　　　　　　#linebreak()年　　月　　日　　　　　　]
      })))
  }
  area([四、项目后期具体工作计划],[内容提示：研究工作中有哪些不足，有哪些问题尚需深入研究，研究工作中的困难、问题和建议及下阶段工作计划等（800 字左右）。],slot("plan"),443pt)
  if not blind {
    br();h([五、指导教师意见])
    block(width:445pt,stroke:.55pt,inset:6pt,breakable:false,{
      [内容提示：项目进展情况、尚待解决的问题、为下一步工作提出建设性意见。]
      v(351pt);align(right)[指导教师签名：　　　　　　　#linebreak()年　　月　　日　　　　　　]
    })
    br();h([六、审核意见])
    let ls=([学院专家初审意见],[学院审核意见],[学校专家评审意见],[学校创新创业学院审核意见])
    let sign=([专家签名：],[（公章）：],[专家签名：],[（盖章）：])
    table(columns:(77pt,368pt),inset:(x:5pt,top:5pt,bottom:7pt),stroke:.55pt,align:center+horizon,
      ..range(4).map(i=>(ls.at(i),table.cell(align:left+top,breakable:false,{
        if i==0 {[主要考察项目的研究进展情况、尚待解决的问题、已取得的阶段性成果、下阶段工作计划、经费安排计划及使用情况等。]}
        v(if i==0 {137pt} else if i < 3 {153pt} else {142pt})
        align(right)[#sign.at(i)　　　　　　#linebreak()年　　月　　日　　　　　]
      }))).flatten())
  }
  if slot("appendix")!=[] {slot("appendix")}
}
