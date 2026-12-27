#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:14pt)
  let blind=meta.is_blind
  let get(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let dv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(r,n)=r.at(n,default:"")
  let all=if blind {()} else {meta.authors}
  let boss=all.at(0,default:(:))
  let team=all.slice(calc.min(1,all.len()))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let unit=if dv("unit")=="" {aff(boss)} else {dv("unit")}
  let class=(general:"常规课题",culture:"习近平文化思想研究专项",ideology:"思想政治教育专项",law:"政法类专项",vocational:"职业教育研究专项").at(get("project_type"),default:"")
  let br()=pagebreak(weak:true)
  let td(n,c)=table.cell(colspan:n,c)
  let hc(h,c)=grid(columns:(0pt,1fr),align:horizon,box(height:h),c)
  let w(s,width)=context {
    for m in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=m.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width <= width {text(t)} else {
        let o="";for c in t.clusters() {if o!="" and measure(text(o+c)).width>width {text(o);linebreak();o=c}else{o+=c}};text(o)
      }
    }
  }
  let span(t)=hc(20pt,align(center,text(font:zh-fangsong,size:16pt,t)))
  set document(title:meta.title,author:all.map(who))
  set page(paper:"a4",margin:(left:65pt,right:66pt,top:105pt,bottom:85pt),footer:context {
    align(center,pad(left:15pt,text(font:latin-serif,size:15pt,counter(page).display("1"))))
  })
  set text(font:zh-serif,size:14pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:14pt,spacing:14pt)
  let cv(f)={
    pad(left:14pt,text(size:16pt)[附件 #if blind [2] else [1]])
    v(13pt*f)
    pad(left:14pt,align(center,{
      text(size:22pt,weight:"bold")[滨州市社会科学规划课题];v(10pt*f)
      text(size:22pt,weight:"bold")[申　请　书]
      if blind {v(10pt*f);text(size:16pt,weight:"bold")[（匿名版）]}
    }))
    v(36pt*f)
    pad(left:76pt,right:66pt,{
      set text(font:zh-fangsong,size:16pt)
      let fields=(([课题类别：],class),([课题名称：],meta.title),([学科分类：],get("discipline"))) + (if blind {()} else {(([课题负责人：],who(boss)),)}) + (([工作单位：],unit),([填表时间：],if dv("date")=="" {"年　月　日"} else {dv("date")}))
      for (n,b) in fields {
        let z=if b=="" {box(height:13pt)} else {w(b,204pt)}
        grid(columns:(116pt,1fr),align:left+bottom,text(tracking:2pt,n),block(width:100%,above:0pt,below:0pt,inset:(bottom:2pt),stroke:(bottom:.5pt),z))
        v(8pt*f)
      }
    })
    v(82pt*f)
    pad(left:13pt,align(center,{text(size:16pt)[滨州市社会科学界联合会];v(15pt*f);text(size:16pt)[2026 年 10 月修订]}))
  }
  context {
    let seek(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:464pt,cv(f))).height < 644pt {seek(l:f,h:h,n:n - 1)} else {seek(l:l,h:f,n:n - 1)}}
    cv(seek())
  }
  if not blind {
    br()
    pad(left:14pt,right:10pt,{
      set text(size:16pt);set par(leading:12pt,spacing:12pt,first-line-indent:1.3em)
      text(weight:"bold")[课题申请人承诺：]
      parbreak();[我对填写的本书各项内容的真实性负责，保证没有知识产权的争议。如获立项，我承诺以本表为有约束力的协议，遵守滨州市社会科学规划课题管理的有关规定，按计划认真开展研究工作，取得预期研究成果。滨州市社会科学规划领导小组办公室有权使用本课题所有数据和资料。]
      v(32pt);align(right,pad(right:3pt,[申请人（签字）：#linebreak()年　月　日]))
    })
  }
  if blind {br()} else {v(175pt)}
  let p=split(dv("profile"))
  {
    set text(font:zh-fangsong,size:16pt)
    let c=if blind {(110pt,114pt,105pt,119pt)} else {(90pt,102pt,52pt,62pt,63pt,95pt)}
    table(columns:c,stroke:.55pt,inset:4pt,align:center+horizon,
      td(c.len(),span([课 题 负 责 人 情 况])),
      ..(if blind {
        (hc(21pt,[课题负责人]),td(3,[]),
          hc(43pt,[研究专业]),[],[手机号码],[],
          hc(21pt,[邮箱]),td(3,[]))
      } else {
        (hc(21pt,[姓名]),w(who(boss),94pt),[年龄],w(at(p,0),54pt),[性别],w(at(p,1),87pt),
          hc(21pt,[工作单位]),td(5,w(unit,363pt)),
          hc(21pt,[职务职称]),td(2,w(at(p,2),145pt)),td(2,[研究专业]),w(at(p,3),87pt),
          hc(21pt,[手机号码]),td(2,w(at(p,4),145pt)),td(2,[邮箱]),w(at(p,5),87pt))
      }))
    let rows=dv("team").split("\n").filter(x=>x!="").map(split)
    let n=if team.len()==0 {5} else {team.len()}
    let d=if blind {(62pt,61pt,119pt,206pt)} else {(58pt,46pt,49pt,111pt,200pt)}
    table(columns:d,stroke:.55pt,inset:4pt,align:center+horizon,
      table.header(repeat:true,td(d.len(),span([课 题 主 要 参 加 人 员])),
        ..(if blind {()} else {([姓名],)}),[性别],[年龄],[职务职称],[工作单位]),
      ..range(n).map(i=>{
        let a=team.at(i,default:(:));let u=rows.at(i,default:())
        if blind {(hc(22pt,[]),[],[],[])}
        else {(hc(22pt,w(who(a),50pt)),w(at(u,0),38pt),w(at(u,1),41pt),w(at(u,2),103pt),w(aff(a),192pt))}
      }).flatten())
  }
  v(13pt)
  table(columns:(90pt,374pt),stroke:.55pt,inset:4pt,align:center+horizon,hc(33pt,text(font:zh-fangsong,size:16pt)[课题名称]),align(left,w(meta.title,366pt)))
  let bx(lbl,c,n,size:14pt)=block(width:100%,above:0pt,below:0pt,stroke:.55pt,inset:7pt,breakable:true,context{
    set text(size:size);lbl
    v(10pt);set text(size:14pt)
    let h=measure(block(width:450pt,c)).height;c
    if h < n {v(n - h)}
  })
  bx([研究本课题的意义、解决的主要问题及研究基本思路（1000 字以下）：],{
    slots.at("body",default:[]);if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
  },169pt)
  bx([完成本课题的条件分析（包括参加人员状况、与本课题有关的资料准备情况和科研手段）（1000 字以下）：],slots.at("conditions",default:[]),207pt)
  br()
  bx([研究实施计划：],slots.at("schedule",default:[]),246pt)
  bx([个人主要研究成果：],if blind {slots.at("blind_works",default:[])} else {slots.at("works",default:[])},238pt,size:16pt)
  if not blind {
    br()
    let rev(l,h,c)=block(width:100%,inset:8pt,above:0pt,below:0pt,stroke:.6pt,breakable:false,{
      text(size:16pt,l);v(h);align(center,text(size:16pt,c));v(22pt)
    })
    rev([课题负责人所在单位对申报本课题的意见：],139pt,[单　位 （公章）#linebreak()年　月　日])
    v(37pt);rev([市社科联审批意见：],139pt,[（公章）#linebreak()年　月　日])
  }
}
