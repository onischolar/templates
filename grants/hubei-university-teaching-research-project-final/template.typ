#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if blind or s==none {""} else {s}}
  let team=if blind {()} else {meta.authors}
  let lead=team.at(0,default:(:))
  let unit(a)=a.at("affiliation_list",default:()).map(b=>b.name).join("；")
  let a={let s=get("school");if s=="" {unit(lead)} else {s}}
  let sep(s)=s.replace("｜","|").split("|")
  let m=get("member_work").split("\n").map(sep)
  let date=sep(get("submit"))
  let slot(k)=slots.at(k,default:[])
  let br()=pagebreak(weak:true)
  let underline(w)=box(width:w,stroke:(bottom:.75pt))
  let folio=context {if counter(page).get().first()>1 {text(font:latin-serif,size:12pt)[— #counter(page).display("1") —]}}
  set document(title:meta.title,author:team.map(v=>v.name))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt)
  set page(paper:"a4",margin:(left:74pt,right:68pt,top:97pt,bottom:85pt),footer:align(left,folio),header:none)
  let w(s,width)=context {
    for q in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=q.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters() {if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c} else {a+=c}}
        text(a)
      }
    }
  }
  let cv(f)={
    v(78pt*f)
    align(center,text(font:zh-serif,weight:"bold",size:28pt)[湖北省高等学校教学研究项目])
    v(30pt*f)
    align(center,text(font:zh-serif,weight:"bold",size:28pt)[结　题　报　告　书])
    v(64pt*f)
    pad(left:40pt,right:38pt,{
      set text(size:16pt)
      for (lab,value) in (([立项编号],get("code")),([项目名称],meta.title),([], ""),([项目负责人],lead.at("name",default:"")),([学校名称],a)) {
        grid(columns:(92pt,1fr),align:left+bottom,lab,block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.7pt),{if value=="" {box(height:16pt)} else {w(value,273pt)}}))
        v(24pt*f)
      }
      grid(columns:(92pt,1fr),align:left+bottom,[填表日期],{
        for (i,s) in (("年"),("月"),("日")).enumerate() {let x=date.at(i,default:"");if x=="" {underline(if i==0 {76pt} else {62pt})} else {x};s}
      })
    })
    v(67pt*f)
    align(center,text(size:16pt)[湖北省教育厅 编制#linebreak()二〇二三年二月])
  }
  context {
    let reserve(s)=measure(block(width:269pt,text(size:16pt,s))).height - 16pt
    let safety=calc.max(0pt,reserve(meta.title)) + calc.max(0pt,reserve(a))
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:453pt,cv(f))).height < 660pt - calc.min(95pt,safety) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  let lo(h,z)=grid(columns:(0pt,1fr),align:left+horizon,box(height:h),z)
  let caption(s)=block(above:0pt,below:0pt,height:30pt,{set text(font:zh-sans,weight:"bold",size:16pt);pad(left:6pt,top:7pt,s)})
  caption([一、项目基本情况])
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let widths=(35.1,24.1,43.2,28.4,35.5,45.4,82.1,100.7,58.4)
  let row(i)={
    let u=team.at(i,default:(:));let p=m.at(i,default:())
    let record=(str(i+1),u.at("name",default:""),p.at(0,default:""),p.at(1,default:""),p.at(2,default:""),p.at(3,default:unit(u)),p.at(4,default:""),"")
    range(8).map(j=>{
      let q=if blind and j>0 {[]} else {w(record.at(j),(widths.at(j+1)-7)*1pt)}
      table.cell(breakable:false,align:center+horizon,if j==0 {lc(34.2pt,q)} else {q})
    })
  }
  context {
  let title-h=measure(block(width:346pt,text(meta.title))).height
  let n=if team.len()==0 {calc.max(1,10 - calc.ceil(calc.max(0pt,title-h - 27pt)/26pt))} else {team.len()}
  block(above:0pt,below:0pt,table(columns:(102.4pt,141.8pt,63.8pt,144.9pt),inset:(x:3.5pt,top:3.5pt,bottom:5.5pt),stroke:.55pt,align:center+horizon,
    lc(35pt,[项目名称]),table.cell(colspan:3,w(meta.title,341pt)),
    lc(35pt,[成果形式]),w(get("form"),130pt),[立项时间],if get("start")=="" {[年　　月　　日]} else {w(get("start"),134pt)},
    lc(35pt,[项目完成时间]),if get("finish")=="" {[年　月　日]} else {w(get("finish"),130pt)},[结题时间],if get("final_date")=="" {[年　　月　　日]} else {w(get("final_date"),134pt)},
    lc(37.4pt,[是否同#linebreak()意结题]),table.cell(colspan:3,[])))
  table(columns:widths.map(x=>x*1pt),inset:(x:3.5pt,top:3.5pt,bottom:5.5pt),stroke:.55pt,align:center+horizon,
    table.cell(rowspan:n+1,align:center+horizon,{set text(size:10.5pt);[项目负责人及主要研究人员（限填10人，其中序号1为项目负责人）]}),
    ..([序号],[姓名],[年龄],[职称],[职务],[工作部门],[在项目研究中从事的具体工作],[签 名]).map(v=>lc(37pt,v)),
    ..range(n).map(row).flatten())
  }
  let box-area(heading,prompt,body,h,width:437pt)={
    br();pad(left:if width==437pt {8pt} else {11pt},{
      pad(left:21pt,caption(heading))
      block(width:width,stroke:.55pt,inset:8pt,above:0pt,below:0pt,breakable:true,{
        context {
          let space=width - 16pt
          let c=if measure(block(width:space,body)).height < 1pt {prompt} else {body}
          c
          let h0=measure(block(width:space,c)).height
          if h0 < h {v(h - h0)}
        }
      })
    })
  }
  let overview={
    slot("body")
    if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}
  }
  box-area([二、研究成果简介],[　　内容提示：该项目研究的目的、意义；研究成果的主要内容、重要观点或对策建议；成果的学术价值、实践意义和社会影响；研究成果和研究方法的特色和重要建树等。字数限定在2000字以内。],overview,606pt)
  box-area([三、项目研究总结报告],[　　内容提示：预定计划执行情况，项目研究和实践情况，研究工作中取得的主要成绩和收获，研究工作有哪些不足，有哪些问题尚需深入研究，研究工作中的困难、问题和建议。],slot("summary"),596pt)
  box-area([四、项目研究形成的主要教学实施方案],[　　内容提示：项目研究成果的形式和在具体教育教学中实际应用的实施方案及成效，包括但不限于人才培养模式改革、人才培养方案修订、课程体系优化、教学内容重组、教学具体环节及评价考核方式改革、教学团队建设、教学质量保障等，形式包括并不限于教学改革研究论文、著作、调研报告、实验报告、人才培养方案、教学计划、教学大纲、课程标准、讲义、教材、实验指导书、教学课件、教学软件等。],slot("implementation"),603pt,width:431pt)
  if not blind {
    br();pad(left:11pt,{
      let review-head(z)=pad(left:21pt,align(left,caption(z)))
      let rowbox(z,height)=table.cell(inset:0pt,lo(height,z))
      let review-body(prompt,gap,sign)={
        pad(left:7pt,right:5pt,prompt);v(gap)
        block(width:100%,breakable:false,align(right,sign))
      }
      table(columns:(431pt,),stroke:.55pt,inset:0pt,
        table.cell(stroke:none,review-head([五、学校审核意见])),
        rowbox(pad(left:6pt,right:6pt,top:4pt,bottom:2pt,review-body([内容提示：项目主持人所在学校对结题的意见，包括对项目研究工作和研究成果的评价等。],102pt,[学校负责人签章　　　#linebreak()年　　　月　　　日])),198pt),
        table.cell(stroke:none,review-head([六、专家结题审核意见])),
        rowbox(pad(left:6pt,right:6pt,top:4pt,bottom:2pt,review-body([内容提示：专家组对项目研究的任务、目标、方法和研究成果等进行评价，是否同意结题。],157pt,[专家组组长签名：　　　　　　　　#linebreak()年　　　月　　　日])),258pt),
         )
      block(breakable:false,above:0pt,below:0pt,table(columns:(431pt,),stroke:.55pt,inset:0pt,
        table.cell(stroke:none,review-head([七、省教育厅对结题的备案意见])),
        table.cell(breakable:false,{
          for i in range(9) {block(width:100%,height:13pt,above:0pt,below:0pt,breakable:false)}
          pad(right:18pt,bottom:5pt,block(width:100%,breakable:false,align(right)[湖北省教育厅（盖章）#linebreak()年　　　月　　　日]))
        })))

    })
  }
  br();pad(left:5pt,{
    v(4pt);text(size:14pt)[附表1]
    align(center,text(font:zh-serif,size:16pt)[结题评审组专家成员一览表])
    v(10pt)
    table(columns:(35pt,57pt,114pt,94pt,78pt,65pt),inset:4pt,stroke:.55pt,align:center+horizon,
      ..([序号],[姓名],[所在单位],[所在部门],[职称/职务],[签 字]).map(z=>lc(40pt,z)),
      ..(range(1,6).map(str)+("……","")).map(i=>(lc(if i=="……" {39pt} else {28pt},i),[],[],[],[],[])).flatten())
    v(5pt);[备注：校外专家占比不低于50%。]
  })
  br();pad(left:8pt,{
    v(4pt);text(size:14pt)[附表2]
    align(center,text(font:zh-serif,size:16pt)[结题评审专家个人意见表])
    v(10pt)
    table(columns:(74pt,113pt,71pt,179pt),inset:4pt,stroke:.55pt,align:center+horizon,
      lc(35pt,[姓　名]),[],[所在单位],[],lc(35pt,[职称/职务]),[],[手　机],[],
      lc(35pt,[从事学科]),[],[主要研究领域或方向],[],
      lc(112pt,[个人简介]),table.cell(colspan:3,[]),
      lc(325pt,[评审意见]),table.cell(colspan:3,align:right+bottom,inset:(x:4pt,top:4pt,bottom:6pt),[签名：　　　　　　#linebreak()年　　　月　　　日]))
  })
}
