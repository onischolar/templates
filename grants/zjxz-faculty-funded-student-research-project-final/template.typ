#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let a=if blind {()}else{meta.authors}
  let lead=a.at(0, default:(:))
  let name(x)=x.at("name",default:"")
  let get(k)=meta.at(k,default:none)
  let val(k)=if get(k)==none {""}else{str(get(k))}
  let priv(k)=if blind {""}else{val(k)}
  let student=if priv("student_school")=="" {lead.at("affiliation_list",default:()).map(x=>x.name).join("；")}else{priv("student_school")}
  let parts(x)=x.replace("｜","|").split("|")
  let at(x,i)=x.at(i,default:"")
  let safe(raw,w)=context {
    let s=if raw==none {""}else{str(raw)}
    for m in s.matches(regex("[!-~]+|[^!-~]+")){
      let z=m.text
      if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width <= w {text(z)}
      else {
        let row=""
        for c in z.clusters() {if row!="" and measure(text(row+c)).width>w {text(row);linebreak();row=c}else{row+=c}}
        text(row)
      }
    }
  }
  let ss(k)=slots.at(k,default:[])
  let funding=parts(priv("funding_items"))
  let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let span(n,x)=table.cell(colspan:n,x)
  set document(title:meta.title,author:a.map(name))
  set page(paper:"us-letter",margin:(top:72pt,bottom:72pt,left:85pt,right:85pt))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:false)
  let cover(f)={
    v(85pt*f)
    set align(center)
    set text(size:22pt)
    [浙江师范大学行知学院]
    v(22pt*f)
    [教师科研经费资助开展大学生人才培养项目]
    v(22pt*f)
    text(tracking:4pt)[结题报告书]
    v(69pt*f)
    set text(size:14pt)
    for (i,(k,x)) in (([项 目 名 称：],meta.title),([起 止 时 间：],if get("project_period")==none {"2026.04-2026.12"}else{val("project_period")}),([项 目 负 责 人：],name(lead)),([所 在 学 院：],student)).enumerate() {
      grid(columns:(146pt,1fr),align:(left,left),pad(left:40pt,k),if (i==1 or i==3) and x=="" {box(width:104pt,height:.6pt,fill:black,baseline:-2pt)}else if i==1 or i==3 {underline(safe(x,294pt))}else{safe(x,294pt)})
      v(17pt*f)
    }
    v(54pt*f)
    text(size:16pt,tracking:3pt)[科 研 部]
    v(14pt*f)
    text(size:16pt,if get("cover_date")==none {[2026 年 12 月]}else{val("cover_date")})
  }
  context {
    let fit(l:0.0,r:1.0,n:9)={
      let m=(l+r)/2
      if n==0 {l}else if measure(block(width:442pt,cover(m))).height < 643pt {fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}
    }
    cover(fit())
  }
  pagebreak(weak:true)
  let head(s)=block(sticky:true,above:0pt,below:13pt,text(size:14pt,weight:"bold",s))
  head([一、项目基本情况])
  let profile=parts(priv("student_profile"))
  let mentor=parts(priv("mentor"))
  {
    set text(font:zh-fangsong)
    let row(h,x)=hc(h,x)
    table(columns:(81pt,110pt,40pt,72pt,46pt,93pt),stroke:.55pt,align:center+horizon,inset:(x:4pt,y:2pt),
      row(30pt,[项目名称]),span(5,safe(meta.title,340pt)),
      row(30pt,[项目负责人]),safe(name(lead),105pt),span(3,[学院/年级/专业]),safe(at(profile,0),83pt),
      row(30pt,[邮箱]),safe(at(profile,1),105pt),span(3,[手机号码]),safe(at(profile,2),83pt),
      row(30pt,[项目组成员]),span(5,if a.len()>1 {for (i,m) in a.slice(1).enumerate() {if i>0 {[；]};safe(name(m),340pt)}}),
      row(44pt,[项目资助\ 教师]),safe(at(mentor,0),105pt),[职称],safe(at(mentor,1),61pt),[所在\ 学院],safe(at(mentor,2),83pt),
    )
    v(12pt)
    block(sticky:true,text(weight:"bold")[资助经费使用情况])
    v(10pt)
    set text(size:10.5pt)
    table(columns:(33pt,128pt,281pt),stroke:.55pt,align:(center+horizon,left+horizon,center+horizon),inset:(x:4pt,y:2pt),
      table.header(repeat:true,hc(30pt,[序号]),align(center)[科 目],[资助 #h(5pt)#{if at(funding,0)=="" {box(width:40pt,height:.45pt,fill:black,baseline:-2pt)}else{underline(safe(at(funding,0),216pt))}}#h(5pt)元]),
      ..("设备费","材料费","差旅费","会议费","合作与交流费","出版/文献/信息传播\n知识产权事务费","劳务费","其他").enumerate().map(((i,s)) => (hc(if i==5 {35pt}else{30pt},text(weight:"bold",str(i+1))),s,safe(at(funding,i+1),260pt))).flatten(),
      span(2,hc(30pt,align(center)[合计（元）])),safe(at(funding,9),260pt),
      span(2,hc(30pt,align(center)[结余（元）])),safe(at(funding,10),260pt),
    )
  }
  pagebreak(weak:true)
  [#metadata(none)<review-start>]
  head([二、项目研究总结])
  let area(label,k,h,bib:false)=block(width:100%,stroke:.55pt,inset:5pt,above:0pt,below:0pt,breakable:true,{
    block(sticky:true,label)
    context {
      let c={ss(k);if bib and (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}}
      c
      let height=measure(block(width:432pt,c)).height
      if height < h {v(h - height)}
    }
  })
  area([1.主要研究内容及研究方法],"body",295pt)
  area([2.主要研究成果及指标完成情况],"achievements",262pt)
  context {if here().page()==locate(<review-start>).page() {pagebreak(weak:true);v(49pt)}}
  area([3.存在问题及进一步研究的思路],"future",328pt)
  area([4.技术研究成果报告],"technical_report",230pt,bib:true)
  if not blind {
    context {if here().page()<=4 {pagebreak(weak:true);v(56pt)}}
    head([三、资助教师及相关审核鉴定意见])
    for (title,sign,h) in (([资助项目教师意见：],[教师签名（盖章）：],161pt),([评审专家组意见：],[评审专家组长签名（盖章）：],175pt),([学院意见：],[负责人签名（盖章）：],173pt)) {
      block(width:100%,stroke:.55pt,inset:5pt,above:0pt,below:0pt,breakable:false,{
        title
        v(h - 54pt)
        align(right,pad(right:101pt,sign))
        v(8pt)
        align(right,pad(right:58pt,[年　　月　　日]))
      })
    }
    context {text(size:10.5pt,str(here().page()))}
  }
}

