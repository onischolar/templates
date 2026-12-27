#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let leader=authors.at(0,default:(:))
  let member=authors.slice(calc.min(1,authors.len()))
  let n(a)=a.at("name",default:"")
  let raw(k)={let z=meta.at(k,default:"");if z==none {""}else{str(z)}}
  let p(k)=if blind{""}else{raw(k)}
  let sl(k)=slots.at(k,default:[])
  let row(x)=x.replace("｜","|").split("|")
  let details=p("team").replace("；",";").split(";").map(row)
  let pos(a,i)=a.at(i,default:"")
  let affiliation(a)=a.at("affiliation_list",default:()).map(x=>x.name).join("；")
  let safe(x,w)=context {
    let z=if x==none{""}else{str(x)}
    for m in z.matches(regex("[!-~]+|[^!-~]+")){
      let v=m.text
      if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w{text(v)}
      else{let t="";for c in v.clusters(){if t!="" and measure(text(t+c)).width>w{text(t);linebreak();t=c}else{t+=c}};text(t)}
    }
  }
  let mincell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let cols(c,x)=table.cell(colspan:c,x)
  let field(k,x)=grid(columns:(80pt,1fr),align:horizon,k,if x=="" {box(width:286pt,height:.5pt,fill:black)}else{block(width:286pt,above:0pt,below:0pt,stroke:(bottom:.5pt),safe(x,280pt))})
  let opt(k)=[#box(width:9pt,height:9pt,baseline:-.1em,stroke:.55pt,if raw("kind")==k {place(dx:1.8pt,dy:1pt,text(font:zh-sans,fill:black,size:7pt)[✓])}else{[]})#h(2pt)#k]
  let cover(q)={
    move(dy:6.4pt,text(font:zh-serif,weight:"bold",size:16pt)[附件2:])
    v(45.2pt*q)
    block(width:458pt,align(center,text(font:zh-sans,size:21.2pt)[2026-2027 年东华大学本科教育教学改革项目]))
    v(46.8pt*q)
    align(center,text(font:zh-sans,size:22pt)[（专创融合）])
    v(56.2pt*q)
    align(center,text(font:zh-serif,size:36pt,weight:"bold")[申#h(18pt)报#h(18pt)书])
    v(81.4pt*q)
    pad(left:0pt,{
      [项目 类 别：　　 #opt("重点项目")　　#opt("一般项目")]
      v(5.3pt*q)
      for (k,x) in (([项目 名 称],meta.title),([项目负责人],n(leader)),([联系 电 话],p("phone")),([申报 单 位],if p("unit")!=""{p("unit")}else{affiliation(leader)})){
        field(k,x)
        v(5.3pt*q)
      }
    })
    v(94.6pt*q)
    align(center,text(font:zh-kai)[东华大学创新创业学院 制表])
    v(5.3pt*q)
    align(center,text(font:zh-kai)[填表日期：#if p("date")=="" {[2026年　 月　 日]}else{p("date")}])
  }
  set document(title:meta.title,author:authors.map(n))
  set page(paper:"a4",margin:(left:90pt,right:73.3pt,top:72pt,bottom:72pt))
  set text(font:zh-fangsong,lang:"zh",size:16pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  show heading: set text(size:16pt)
  set par(leading:10pt,spacing:10pt)
  context {
    let fit(l:0.0,r:1.0,n:8)={let x=(l+r)/2;if n==0{l}else if measure(block(width:432pt,cover(x))).height < 692pt{fit(l:x,r:r,n:n - 1)}else{fit(l:l,r:x,n:n - 1)}}
    cover(fit())
  }
  pagebreak(weak:true)
  align(center,text(font:zh-serif,size:19pt,weight:"bold")[填 表 说 明])
  v(17pt)
  text(size:12pt)[1．项目名称：字数（含符号）不超过35个汉字。]
  v(8pt)
  text(size:12pt)[2. 本申报书统一用A4纸双面打印，正文内容所用字型应不小于4号字。]
  pagebreak(weak:true)
  let head(x)=block(sticky:true,above:17pt,below:6pt,text(font:zh-fangsong,size:16pt,weight:"bold",x))
  let frame(x)=block(width:100%,inset:5pt,stroke:.55pt,breakable:true,above:0pt,below:0pt,x)
  let room(h,x)=context {let y=measure(block(width:421pt,x)).height;x;if y < h{v(h - y)}}
  let leadfield=row(p("leader"))
  v(8.5pt)
  head([一、项目负责人情况])
  {
    set text(font:zh-kai,size:12pt)
    show heading: set text(size:12pt)
    let ww=(27pt,70.8pt,71.9pt,50pt,48.9pt,74.2pt,1fr)
    let vert(x)=stack(dir:ttb,spacing:if x=="项目负责人" {36pt} else {12pt},..x.clusters().map(c=>text(c)))
    let cv=if blind {[]} else {sl("cv")}
    let track=if blind {[]} else {sl("track")}
    let tr=(cols(2,mincell(16.5pt,[项目名称])),cols(5,safe(meta.title,320pt)))
    let identity=([姓名],safe(n(leader),63pt),[性别],safe(pos(leadfield,0),40pt),[出生年月],safe(pos(leadfield,1),78pt))
    let title-row=(mincell(29.6pt,[职称]),safe(pos(leadfield,2),64pt),cols(3,[所从事专业]),safe(pos(leadfield,3),78pt))
    let body-row(k,h,x)=(mincell(h,vert(k)),table.cell(colspan:5,align:left+top,x))
    context {
      let opt=measure(block(width:324pt,cv)).height <= 189pt and measure(block(width:324pt,track)).height <= 297pt
      if opt {
        move(dx:-5.4pt,table(columns:ww,align:center+horizon,inset:(x:4pt,y:4pt),stroke:.5pt,
          ..tr,table.cell(rowspan:4,vert("项目负责人")),..identity,..title-row,
          ..body-row("主要教学工作简历",196.3pt,cv),..body-row("主要教育教学研究领域及成果",304.5pt,track)))
      } else {
        table(columns:ww,align:center+horizon,inset:(x:4pt,y:4pt),stroke:.5pt,
          ..tr,table.cell(rowspan:2,vert("项目负责人")),..identity,..title-row)
        let leadrow(k,h,x)=table(columns:(27pt,70.8pt,1fr),align:center+horizon,inset:(x:4pt,y:4pt),stroke:.5pt,
          [],mincell(h,vert(k)),table.cell(align:left+top,room(h,x)))
        leadrow("主要教学工作简历",196.3pt,cv)
        leadrow("主要教育教学研究领域及成果",304.5pt,track)
      }
    }
  }
  head([二、项目主要成员情况])
  {
    set text(font:zh-kai,size:12pt)
    show heading: set text(size:12pt)
    let w=(27pt,49pt,95pt,50pt,55pt,86pt,1fr)
    let header=table.header([主要成员情况],[姓名],[工作单位],[年龄],[专业技术职务],[承担工作],[签字])
    let person(i)={
      let a=member.at(i,default:(:))
      let d=details.at(i,default:())
      (mincell(32pt,[]),safe(n(a),39pt),safe(affiliation(a),84pt),safe(pos(d,0),40pt),safe(pos(d,1),45pt),safe(pos(d,2),75pt),[])
    }
    table(columns:w,stroke:.5pt,align:center+horizon,inset:4pt,header,..range(calc.max(2,member.len())).map(person).flatten())
  }
  head([三、项目论证])
  let sections=(
    ([（一）项目简介及拟主要解决的教学问题（包括已有研究和实践基础）], "body",429pt),
    ([（二）项目拟解决教学问题的方法],"method",125pt),
    ([（三）项目的创新点],"innovation",127pt),
    ([（四）项目的进度安排（包括实践的进度安排）],"schedule",85pt),
    ([（五）人才培养的预期效果],"effect",84pt),
    ([（六）项目的成果形式（如研究论文、总结报告、培养方案等）],"results",74pt),
    ([（七）经费概算],"budget",83pt),
  )
  for (name,k,h) in sections {
    frame({block(sticky:true,below:9pt,name);room(h,{sl(k);if k=="body" and (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}})})
  }
  pagebreak(weak:true)
  let sign(title,extra,h)={
    head(title)
    frame({
      set text(size:14pt)
      v(h)
      block(breakable:false,above:0pt,below:0pt,grid(columns:(1fr,1fr),align:(center,center),if extra{[单 位（盖章）]}else{[]},stack(dir:ttb,spacing:12pt,[负责人（签章）],[年　　月　　日])))
    })
  }
  sign([四、项目所在学院意见],true,133pt)
  v(20pt)
  sign([五、教改项目专家组评议意见],false,90pt)
  v(20pt)
  sign([六．学校审定意见],true,111pt)
}
