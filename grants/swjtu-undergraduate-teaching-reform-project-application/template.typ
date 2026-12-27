#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.at("is_blind",default:false)
  let a=if blind{()}else{meta.at("authors",default:())}
  let aa=a.slice(0,calc.min(9,a.len()))
  let lead=aa.at(0,default:(:))
  let name(u)=u.at("name",default:"")
  let dept(u)=u.at("affiliation_list",default:()).map(e=>e.name).dedup().join("；")
  let val(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
  let priv(k)=if blind{""}else{val(k)}
  let slot(k)=slots.at(k,default:[])
  let present(x)=x not in ("",none,[],())
  let category=if val("project_category")=="key"{[重点项目]}else{[一般项目]}
  let tx(n,c,font:zh-serif,bold:false)=text(font:font,lang:"zh",size:n,top-edge:n,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},c)
  let rule(v)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),{set par(leading:4pt,spacing:4pt);tx(14pt,if present(v){v}else{[ ]})})
  let item(k,v)=pad(left:77pt,right:66pt,grid(columns:(105pt,1fr),align:left+horizon,tx(14pt,k),rule(v)))
  let anchors(i)=context {
    let n=counter(page).get().first()
    if calc.odd(n){align(right,tx(10.5pt,[—#n—]))}else{align(left,tx(10.5pt,[—#n—]))}
  }
  let title(t)=block(width:100%,sticky:true,above:8pt,below:10pt,tx(14pt,t,font:zh-sans,bold:true))
  let frame(t,x,min:0pt)=block(width:100%,breakable:true,stroke:.7pt,above:0pt,below:0pt,inset:(x:7pt,y:6pt),{
    block(sticky:true,below:9pt,tx(12pt,t,bold:true))
    if min > 0pt{
      context{let h=measure(block(width:428pt,x)).height;x;if h < min{v(min - h)}}
    } else {x}
  })
  let details=priv("member_details").split("；").map(x=>x.split("｜"))
  let members=aa.slice(calc.min(1,aa.len()))
  let dates=priv("leader_details").split("｜")
  set document(title:meta.title,author:aa.map(name))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:9pt,spacing:9pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:9pt,below:9pt)
  show heading: set text(size:12pt)
  show figure:set block(above:21pt,below:21pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(stroke:.55pt,inset:(x:4pt,y:5pt))
  set footnote(numbering:"1")
  {
    set page(paper:"a4",margin:(x:76pt,top:70pt,bottom:76pt))
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    tx(11pt,[附件 3])
    v(165pt)
    align(center,tx(20pt,[西南交通大学 2026—2028 年（本科）教育教学],font:zh-sans,bold:true))
    v(74pt)
    align(center,tx(20pt,[研究与改革项目立项申报书],font:zh-sans,bold:true))
    v(41pt)
    item([项目名称],meta.title)
    v(8pt)
    item([项目类别],category)
    v(8pt)
    item([负责人],name(lead))
    v(8pt)
    item([参与人],members.map(name).join("、"))
    v(8pt)
    item([工作单位],if present(priv("institution")){priv("institution")}else{dept(lead)})
    v(8pt)
    item([联系电话],priv("phone"))
    v(8pt)
    item([申请日期],priv("fill_date"))
    v(1fr)
    align(center,tx(14pt,[西南交通大学]))
    v(10pt)
    align(center,tx(14pt,[2026 年 4 月印制]))
  }
  {
    set page(paper:"a4",margin:(x:76pt,top:72pt,bottom:63pt),footer-descent:31%,footer:anchors(1))
    counter(page).update(1)
    {
      set text(size:10.5pt,top-edge:10.5pt)
      show heading: set text(size:10.5pt)
      table(columns:(65pt,1fr,59pt,1fr,65pt,1fr),
        [姓 名],name(lead),[性别],dates.at(0,default:""),[出生年月],dates.at(1,default:""),
        [专业技术职务],dates.at(2,default:""),[行政职务],dates.at(3,default:""),[研究领域],dates.at(4,default:""),
        [工作单位],dept(lead),[联系电话],priv("phone"),[邮政编码],dates.at(5,default:""),
        [通讯地址],table.cell(colspan:2,dates.at(6,default:"")),[E-mail],table.cell(colspan:2,lead.at("email",default:"")))
      if not blind {
        frame([1. 主要教学工作简历],slot("career"))
        frame([2. 主要教育教学研究领域及成果],slot("teaching-research"))
      }
      if members.len()>0 {
        table(columns:(51pt,44pt,58pt,51pt,64pt,66pt,62pt,47pt),align:left+horizon,
          table.header([姓 名],[出生年月],[专业技术职务],[行政职务],[工作单位],[主要研究领域],[承担工作],[签章]),
          ..members.enumerate().map(((i,u))=>{
            let d=details.at(i,default:())
            (name(u),d.at(0,default:""),d.at(1,default:""),d.at(2,default:""),dept(u),d.at(3,default:""),d.at(4,default:""),[])
          }).flatten())
      }
    }
    title([一、立项依据及目标])
    frame([1．项目研究基础（不超过 1000 字）],slot("foundation"),min:65pt)
    frame([2．项目拟解决的问题和工作目标（不超过 1000 字）],slot("objectives"),min:65pt)
    frame([3．项目工作思路与举措（不超过 1000 字）],slots.body)
    frame([4．项目创新点（不超过 600 字）],slot("novelty"),min:60pt)
    frame([5．项目计划与预期成果（不超过 800 字）],slot("plan-results"),min:60pt)
    frame([二、政策与经费保障],slot("funding"),min:60pt)
    if present(slot("bibliography")){render-bib(slot("bibliography"))}
  }
}
