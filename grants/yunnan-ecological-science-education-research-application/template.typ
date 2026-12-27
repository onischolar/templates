#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let outline = ("按照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范，5000字以内。",
 "1. [选题说明]  选题所研究的具体问题、研究视角和核心概念（300字以内）。",
 "2. [选题依据]  国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。",
 "3. [研究内容]  课题研究的主要目标、重点难点、框架思路、研究计划及其可行性等。（框架思路要列出提纲或目录）",
 "4. [创新之处]  在学术观点、研究方法等方面的特色和创新。",
 "5. [预期成果]  成果形式、宣传转化及预期学术价值和预期效益等。（略写）",
 "6. [参考文献]  主要中外参考文献。（略写）",)
#let notes = ("1.预期研究成果的数量和形式应科学合理，确保质量和学术水准。",
 "2.课题申请人自行确定预期研究成果的形式、数量等，一经立项，不得擅自变更。课题申报时承诺的研究成果为立项评审时的重要参考和结题鉴定评审时必须达到的要件。",
 "3.本表内容与《活页》的预期研究成果内容（申请人信息隐匿）一致。",
 "4.“备注”档不强制要求填写。若申请人有意向，可对应备注成果是否发表或出版，以及发表刊物的级别。",)
#let pledge = "本人承诺对本《申报书》所填各项内容的真实性和有效性负责，保证政治方向、研究导向、价值取向正确，无知识产权争议与科研诚信问题。如获准立项，将严格按计划开展研究，遵守相关管理规定，按时完成研究任务。若填报失实或违反规定，愿承担全部责任。"
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(s,i)=s.at(i,default:"")
  let rows(s)=s.split("\n").filter(s=>s!="").map(split)
  let team=if blind {()} else {meta.authors}
  let lead=team.at(0,default:(:))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let inst=if pv("unit")=="" {aff(lead)} else {pv("unit")}
  let kind=get("kind")
  let chosen=(eco:"生态文明教育",science:"科学教育").at(kind,default:"")
  let br()=pagebreak(weak:true)
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let hd(z)=block(above:0pt,below:5pt,pad(left:16pt,text(font:zh-sans,size:14pt,weight:"bold",z)))
  let td(n,z)=table.cell(colspan:n,z)
  set document(title:meta.title,author:team.map(a=>a.name))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt)
  set page(paper:"a4",margin:(left:74pt,right:74pt,top:72pt,bottom:63pt),header:none,footer:none)
  let w(s,width)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}}
        text(a)
      }
    }
  }
  let cv(f)={
    text(font:zh-sans,size:16pt)[附件 1]
    v(21pt*f)
    align(left,move(dx:-74pt,table(columns:(68pt,90pt),stroke:.6pt,inset:5pt,align:center+horizon,[编号],lc(22pt,w(pv("code"),79pt)))))
    v(80pt*f)
    align(center,{set text(font:zh-serif,weight:"bold",size:18pt);[云南省生态文明教育、科学教育研究课题#linebreak()申报书]})
    v(46pt*f)
    pad(left:64pt,right:77pt,{
      set text(font:zh-sans,size:16pt)
      for (a,b) in (([课题名称],meta.title),([申 请 人],lead.at("name",default:"")),([推荐单位],inst),([课题类别],chosen),([填表日期],pv("submitted"))) {
        grid(columns:(91pt,1fr),align:left+bottom,a,block(width:100%,above:0pt,below:0pt,stroke:(bottom:.65pt),inset:(bottom:3pt),if b=="" {box(height:16pt)} else {w(b,213pt)}))
        v(55pt*f)
      }
    })
    v(1pt*f)
    align(center,text(font:zh-kai,size:16pt)[云南省教育厅#linebreak()2026 年 11 月])
  }
  context {
    let safety=calc.max(0pt,measure(block(width:214pt,text(size:16pt,meta.title))).height - 25pt)+calc.max(0pt,measure(block(width:214pt,text(size:16pt,inst))).height - 25pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:447pt,cv(f))).height < 701pt - calc.min(safety,110pt) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br();hd([一、基本信息])
  let a=split(pv("leader_info"))
  table(columns:(80pt,103pt,52pt,76pt,50pt,86pt),stroke:.65pt,inset:5pt,align:center+horizon,
    lc(29pt,[课题名称]),td(5,w(meta.title,352pt)),
    lc(28pt,[课题类别]),td(5,[#if kind=="eco" {[☑]} else {[□]}生态文明教育　　　#if kind=="science" {[☑]} else {[□]}科学教育]),
    lc(29pt,[负责人]),w(lead.at("name",default:""),92pt),[性别],w(at(a,0),65pt),[年龄],w(at(a,1),75pt),
    lc(30pt,[学　历]),w(at(a,2),92pt),[专业],w(at(a,3),65pt),[职称],w(at(a,4),75pt),
    lc(29pt,[工作单位]),td(2,w(aff(lead),145pt)),[联系电话],td(2,w(at(a,5),125pt)))
  let d=rows(pv("team_info"));let cols=(44pt,58pt,75pt,69pt,53pt,80pt,68pt)
  table(columns:cols,stroke:.65pt,inset:4pt,align:center+horizon,
    table.header(repeat:true,td(7,align(left)[课题组成员（负责人和课题组成员不超过 10 人）]),
      ..([序号],[姓名],[出生年月],[专业],[职称],[工作单位],[本人签字]).map(z=>lc(28pt,z))),
    ..range(if team.len()==0 {10} else {team.len()}).map(i=>{
      let m=team.at(i,default:(:));let r=d.at(i,default:());let vals=(str(i+1),m.at("name",default:""),at(r,0),at(r,1),at(r,2),aff(m),"")
      vals.enumerate().map(((j,s))=>table.cell(breakable:false,if j==0 {lc(30pt,w(s,cols.at(j) - 8pt))}else{w(s,cols.at(j) - 8pt)}))
    }).flatten())
  let history(title,help,k,cs,labels)={
    br();hd(title);if help!=[] {align(center,help);v(5pt)}
    pad(left:9pt,table(columns:cs,stroke:.65pt,inset:4pt,align:center+horizon,
      table.header(repeat:true,..labels.map(s=>lc(20pt,s))),
      ..range(if rows(pv(k)).len()==0 {6} else {rows(pv(k)).len()}).map(i=>{
        let a=rows(pv(k)).at(i,default:())
        labels.enumerate().map(((j,_))=>table.cell(breakable:false,if j==0 {lc(21pt,w(at(a,0),cs.at(0) - 9pt))} else {w(at(a,j),cs.at(j) - 9pt)}))
      }).flatten()))
  }
  if not blind {
    history([二、负责人和课题组成员近三年来取得的与本课题有关的研究成果],[],"prior_results",(69pt,56pt,57pt,144pt,102pt),([成果名称],[作者],[成果形式],[发表刊物或出版单位],[发表出版时间]))
    history([三、负责人和课题组成员五年以来承担的研究课题],[（如课题已结题，请提供结题证书）],"prior_projects",(86pt,86pt,86pt,86pt,86pt),([课题名称],[课题类别],[批准时间],[批准单位],[完成情况]))
  }
  if blind {br()} else {v(32pt)}
  hd([四、课题设计论证])
  pad(left:15pt,{
    block(width:418pt,above:0pt,below:0pt,stroke:.65pt,inset:7pt,breakable:true,context {
      let z={slots.at("body",default:[]);if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}}
      let c=if measure(block(width:404pt,z)).height < 1pt {{set text(size:10.5pt);for q in outline {text(q);parbreak()}}} else {z}
      c;let h=measure(block(width:404pt,c)).height;if h < 674pt {let n=calc.floor((674pt - h)/22pt);for i in range(n) {block(width:100%,height:22pt,above:0pt,below:0pt,breakable:false)};v(674pt - h - n*22pt)}
    })
  })
  v(18pt);pad(left:15pt,{
    let z=rows(get("expected"));let cs=(42pt,174pt,81pt,68pt,53pt)
    table(columns:cs,stroke:.65pt,inset:5pt,align:center+horizon,
      table.header(repeat:true,table.cell(colspan:5,stroke:none,inset:0pt,align:left,hd([五、预期研究成果])),table.cell(colspan:5,lc(39pt,text(size:14pt)[最终研究成果（研究报告、成果简介为必要件）])),
        ..([序号],[成果名称],[成果形式],[负责人],[备注]).map(s=>lc(43pt,text(size:14pt,s)))),
      ..range(if z.len()==0 {5} else {calc.max(2,z.len())}).map(i=>{
        let q=z.at(i,default:());let form=if i==0 {"研究报告"} else if i==1 {"成果简介"} else {at(q,2)}
        let p=(if at(q,0)=="" {str(i+1)} else {at(q,0)},at(q,1),form,if blind {""} else {at(q,3)},at(q,4))
        p.enumerate().map(((j,s))=>table.cell(breakable:false,if j==0 {lc(if z.len()==0 {51pt} else {40pt},w(s,cs.at(j) - 10pt))} else {w(s,cs.at(j) - 10pt)}))
      }).flatten())
    v(7pt);[注：];parbreak()
    for p in notes {text(p);parbreak()}
  })
  if not blind {
    v(28pt)
    block(width:100%,breakable:false,pad(left:-29pt,right:-28pt,{
      hd([六、申请人承诺]);v(16pt)
      block(width:504pt,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{
        set text(size:16pt);set par(leading:12pt,spacing:12pt)
        [　　#pledge];v(71pt);align(right)[申请人（签字）：　　　　　　#linebreak()年　　月　　日　　　　　　]
      })
    }))
    br()
    pad(left:-29pt,right:-28pt,{
      hd([七、申请人所在单位意见]);v(28pt)
      block(width:504pt,stroke:.65pt,inset:6pt,above:0pt,below:0pt,breakable:false,{
        v(89pt);align(center,text(size:16pt)[（单位公章）#linebreak()年　　月　　日]);v(87pt)
      })
    })
  }
}
