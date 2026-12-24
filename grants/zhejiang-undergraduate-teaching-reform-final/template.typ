#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let v0(k)=meta.at(k,default:none)
  let val(k)=if v0(k)==none {""}else {v0(k)}
  let pv(k)=if named {val(k)}else {""}
  let s(k)=slots.at(k,default:none)
  let priv(k)=if named {s(k)}else {none}
  let has(x)=x not in (none,"",[],[ ])
  let fs=zh-fangsong
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let persons=if named {meta.authors.map(a=>a.name)}else {()}
  let name=if named {if has(pv("lead")) {pv("lead")}else {persons.join("、")}}else {""}
  let wd=446.25pt
  let tx(a,x,font:fs,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:fs,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let br()=pagebreak(weak:true)
  set document(title:meta.title,author:persons)
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set text(font:fs,size:16pt,top-edge:16pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(l,x,n)=grid(columns:(n,1fr),align:left+bottom,
    tx(16pt,l),
    block(width:100%,inset:(bottom:2pt),above:0pt,below:0pt,stroke:(bottom:.5pt),
      if has(x) {tx(16pt,x)}else {[#h(1pt)]}))
  v(3pt);tx(16pt,[附件 2],font:he)
  v(14pt);ct(22pt,[浙江省高等教育教学改革项目],font:sg,bold:true)
  v(16pt);ct(22pt,[结题验收报告],font:sg,bold:true)
  context {
    let added=calc.max(0pt,measure(block(width:225pt,tx(16pt,meta.title))).height - 19pt)
    v(calc.max(24pt,46pt - .21*added))
    pad(left:42pt,right:42pt,{
      let items=(([项目编号：],pv("project_no"),91pt),([项目名称：],meta.title,91pt),([起止时间：],val("period"),91pt),
        ([项目负责人（签名）：],name,171pt),([所在学校（盖章）：],pv("institution"),155pt),([联系电话：],pv("telephone"),91pt))
      for (i,vv) in items.enumerate() {
        field(..vv)
        if i < 5 {v(calc.max(20pt,40pt - .12*added))}
      }
    })
    v(calc.max(16pt,106pt - .4*added))
    ct(16pt,[浙江省教育厅]);v(24pt);ct(16pt,[2026 年 11 月制])
  }
  br()
  let section(h,x,min:100pt,seal:false,seal-pad:30pt,w:wd)=pad(x:(415.3pt - w)/2,block(width:w,above:0pt,below:0pt,breakable:true,
    stroke:.5pt,inset:(x:5pt,y:4pt),{
      block(width:100%,above:0pt,below:0pt,sticky:true,align(left,tx(16pt,h)))
      if has(x) {
        align(left,{
          set text(size:14pt,top-edge:14pt)
          set par(leading:6pt,spacing:6pt,justify:true)
          x
        })
        context {
          let hh=measure(block(width:w - 10pt,above:0pt,below:0pt,x)).height
          if hh < min {v(min - hh)}
        }
      }else {v(min)}
      if seal {
        v(9pt)
        align(right,pad(right:seal-pad,[（盖章）#linebreak()#v(19pt)年　　月　　日]))
      }
    }))
  let refs=slots.bib_entries
  let manual=slots.at("bib_manual",default:none)
  let has-manual=has(manual)
  let main=s("body")
  let summary=s("abstract")
  let work=if has(summary) or has(main) or has-manual or refs.len()>0 {[
    #if has(summary) {summary}
    #if has(main) {if has(summary) {parbreak()};main}
    #if has-manual or refs.len()>0 {v(12pt);if has-manual {set par(first-line-indent:0pt);manual};if refs.len()>0 {oni-bib-default(mode:"hanging",entries:refs)}}
  ]}else {none}
  section([一、改革研究与实践工作总结（可加页）],work,min:654.75pt)
  br()
  v(13.35pt)
  section([二、立项时预期成果与效果（按原立项申请书填写）],s("expected"),min:140.65pt)
  section([三、改革研究与实践成果（教学大纲、指标体系、培养模式、教材、论文、专著、成果专利等清单，刊物论著需注明名称、发表时间及卷期号，非省级鉴定需注明成果名称、组织鉴定单位、鉴定日期，专利需注明名称、类别、获准专利国别、批准日期、专利号，须注明本人排序）（可加页）],priv("outcomes"),min:69pt)
  section([四、经费使用情况],priv("finance"),min:179pt)
  br()
  section([五、教改项目结题验收专家组意见：],priv("expert-opinion"),min:217pt,seal:true,seal-pad:42pt,w:441pt)
  section([六、学校意见：],priv("school-opinion"),min:266pt,seal:true,seal-pad:89pt,w:441pt)
}
