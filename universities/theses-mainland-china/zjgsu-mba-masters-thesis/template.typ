#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind",default:false)
  let team=if blind {()} else {m("authors",default:())}
  let names=team.map(a=>a.at("name",default:"")).filter(has).join("、")
  let names-en=team.map(a=>{let n=a.at("name_en",default:"");if has(n) {n} else {a.at("name",default:"")}}).filter(has).join(", ")
  let t=m("title")
  let e=m("title_en")
  let public-dir=m("direction")
  let black=latin-serif.slice(0,2)+zh-sans
  let arial=latin-sans.slice(1,3)
  let face=zh-serif
  let cn-width=415.3pt
  let toc-title=<mba-zjgsu-toc-title>
  let body-mark=<mba-zjgsu-body>
  let heading-mark=<mba-zjgsu-heading>
  let show-front=<mba-zjgsu-front>
  let tag(v,k)=[#metadata(v)#k]
  let tx(x,z:12pt,f:face,b:false)=text(x,font:f,size:z,weight:if b {"bold"} else {"regular"},top-edge:z,bottom-edge:0pt)
  let plain(x)={set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt);x}
  let blockline(x)=block(width:100%,above:0pt,below:0pt,plain(x))
  let centerline(x)=blockline(align(center,plain(x)))
  let pg()=pagebreak(weak:true)
  let under(c,w)=block(width:w,above:0pt,below:0pt,inset:(bottom:2pt),stroke:(bottom:.55pt),plain(c))
  set document(title:t,author:())
  set text(font:face,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:11.4pt,spacing:11.4pt)
  let mode=m("study_mode",default:"unset")
  let tick(active)=box(width:7.4pt,height:7.4pt,baseline:1pt,stroke:.48pt,if active {
    place(top+left,line(start:(1.25pt,3.55pt),end:(3pt,5.3pt),stroke:.65pt))
    place(top+left,line(start:(3pt,5.3pt),end:(6.1pt,1.6pt),stroke:.65pt))
  })
  let boxes(z:9pt)=tx([#tick(mode=="full_time")全日制　 #tick(mode=="part_time")非全日制],z:z)
  let privacy=(public:"公开",internal:"内部",secret:"秘密",confidential:"机密").at(m("confidentiality",default:"unset"),default:"")
  if blind {
    page(margin:(top:70.9pt,left:76.55pt,right:76.55pt,bottom:70.9pt),context {
      show: plain
      blockline(boxes(z:10.5pt))
      v(81pt)
      centerline(tx([浙 江 省 硕 士 学 位 论 文],z:30pt,f:black,b:true))
      v(51.8pt)
      centerline(tx([（专业学位）],z:28pt,f:black,b:true))
      v(114.8pt)
      let row(x)=block(width:100%,above:0pt,below:0pt,breakable:false,pad(left:28.75pt,tx(x,z:18pt,f:black,b:true)))
      let over=calc.max(0pt,measure(block(width:413.45pt,plain(tx([论文题目：#t],z:18pt,f:black,b:true)))).height - 18pt)
      row([论文题目：#t])
      v(calc.max(19pt,97.6pt - over))
      row([专业学位类别及领域：工商管理硕士])
      v(97.6pt)
      row([专业类别代码：125100])
      v(97.6pt)
      row([研究方向：#public-dir])
    })
  } else {
    page(margin:(top:35.45pt,left:90pt,right:90pt,bottom:52pt),{
      v(48.2pt)
      blockline(grid(columns:(234pt,1fr),tx([密级：#privacy],z:9pt),tx([中图分类号：#m("classification")],z:9pt)))
      v(15.7pt)
      blockline(boxes())
      v(11.2pt)
      blockline(pad(left:7.5pt,grid(columns:(66.55pt,333.6pt),gutter:.15pt,align:left+bottom,image("cn-crest.png",alt:"浙江工商大学校徽",width:66.55pt),image("cn-wordmark.png",alt:"浙江工商大学校名",width:333.6pt))))
      v(36pt)
      centerline(tx([工商管理硕士（MBA）],z:42pt,f:black,b:true))
      v(12.5pt)
      centerline(tx([学位论文],z:42pt,f:black,b:true))
      v(14.2pt)
      centerline(tx([（专业学位）],z:28pt,f:black,b:true))
      v(39.3pt)
      blockline(grid(columns:(81pt,288pt),tx([论文题目：],z:16pt,f:black,b:true),under(align(center,tx(t,z:16pt,f:black,b:true)),288pt)))
      v(22.5pt)
      for (label,val) in (([作者姓名：],names),([专业学位类别：],"工商管理硕士"),([专业学位领域：],"MBA"),([研究方向：],public-dir),([指导教师：],m("supervisor_zh"))) {
        let pad-width=if label in ([专业学位类别：],[专业学位领域：]) {115pt} else {87.5pt}
        block(width:100%,above:0pt,below:18pt,pad(left:47.5pt,grid(columns:(pad-width,180pt),tx(label,z:16pt,f:zh-kai,b:true),under(tx(if has(val) {val} else {text(" ")},z:16pt,f:zh-kai,b:true),180pt))))
      }
      v(19pt)
      centerline(tx([提交日期：#m("date_zh")],z:16pt,f:zh-kai,b:true))
    })
    page(margin:(top:72pt,left:90pt,right:90pt,bottom:65pt),context {
      centerline(tx([Dissertation Submitted to Zhejiang Gongshang University],z:16pt,f:latin-serif,b:true))
      v(12.2pt)
      centerline(tx([for Master of Business Administration],z:16pt,f:latin-serif,b:true))
      let title-en=if has(e) {e} else {[Title]}
      let author-en=names-en
      let supervisor-en=m("supervisor_en")
      let over-title=calc.max(0pt,measure(block(width:415.3pt,plain(tx(title-en,z:16pt,f:latin-serif)))).height - 16pt)
      let over-fields=(author-en,supervisor-en).map(v=>calc.max(0pt,measure(block(width:180pt,plain(tx(v,z:15pt,f:latin-serif,b:true)))).height - 15pt)).sum()
      v(88pt)
      centerline(tx(title-en,z:16pt,f:latin-serif))
      v(49.8pt)
      for (l,val) in (([Author:],author-en),([Major:],[Master of Business Administration]),([Supervisor:],supervisor-en)) {
        let text-val=tx(if has(val) {val} else {text(" ")},z:15pt,f:latin-serif,b:true)
        let field=if l==[Major:] {block(width:236pt,above:0pt,below:0pt,{place(top+left,dy:17pt,line(length:180pt,stroke:.55pt));plain(text-val)})} else {under(text-val,180pt)}
        block(width:100%,above:0pt,below:37pt,pad(left:41.5pt,grid(columns:(93.5pt,236pt),tx(l,z:15pt,f:latin-serif,b:true),field)))
      }
      v(calc.max(14pt,93.9pt - over-title - over-fields))
      blockline(pad(left:134.75pt,image("en-crest.png",alt:"浙江工商大学校徽",width:130pt)))
      v(18.2pt)
      for l in (m("date_en"),[School of Business Administration (MBA School )],[Zhejiang Gongshang University],[Hangzhou, 310018, P. R. China]) {
        block(width:100%,above:0pt,below:10.8pt,align(center,plain(tx(l,z:15pt,f:latin-serif,b:true))))
      }
    })
  }
  let folio(loc)={
    let pos=query(body-mark).at(0,default:none)
    if pos==none {1} else {loc.page() - pos.location().page() + 1}
  }
  let furniture(x,w)=context {
    place(top+left,dx:x,dy:46.8pt,box(width:w,align(center,tx(t,z:9pt))))
    place(top+left,dx:x,dy:60.5pt,line(length:w,stroke:.55pt))
    let j=folio(here())
    if j > 0 {
      place(top+left,dx:469.9pt,dy:782.3pt,box(width:30.3pt,align(right,tx(str(j),z:9pt,f:arial))))
    }
  }
  set page(paper:"a4",margin:(left:90pt,right:73.3pt,top:72pt,bottom:72pt),background:furniture(90pt,431.97pt))
  let big(x,g:16pt,z:16pt,f:black)=block(width:100%,above:0pt,below:g,sticky:true,align(center,plain(tx(x,z:z,f:f))))
  tag(none,show-front)
  context {
    let a=s("abstract")
    if a!=[] {
      v(8.5pt)
      big(t,g:32pt)
      big([摘　要],g:34pt)
      {set text(font:face,size:14pt,top-edge:14pt,bottom-edge:0pt);set par(first-line-indent:(amount:28pt,all:true),leading:7pt,spacing:7pt);a}
      if m("keywords_list",default:()).len() > 0 {v(15pt);blockline([#tx([关键词：],z:14pt,b:true)#tx(m("keywords_list",default:()).join("，"),z:14pt)])}
      pg()
    }
    let b=s("abstract-en")
    if b!=[] {
      v(6.7pt)
      block(width:100%,above:0pt,below:64pt,sticky:true,pad(x:18pt,align(center,plain(tx(upper(e),z:14pt,f:arial)))))
      big([ABSTRACT],g:47pt,z:14pt,f:arial)
      {set text(font:arial,size:14pt,top-edge:14pt,bottom-edge:0pt,lang:"en");set par(first-line-indent:(amount:14pt,all:true),leading:7pt,spacing:7pt);b}
      if m("keywords_en_list",default:()).len() > 0 {v(28pt);blockline([#tx([KEYWORDS: ],z:12pt,f:arial,b:true)#tx(lower(m("keywords_en_list",default:()).join(", ")),z:12pt,f:arial)])}
      pg()
    }
  }
  let hnum(..tt)={
    let seq=tt.pos();let n=seq.last()
    if seq.len()==1 {numbering("第一章",n)}
    else if seq.len()==2 {numbering("第一节",n)}
    else if seq.len()==3 {numbering("一、",n)}
    else if seq.len()==4 {numbering("(一)",n)}
    else if seq.len()==5 {numbering("1．",n)}
    else {numbering("(1)",n)}
  }
  let pre(h)=if h.numbering==none {[]} else {context hnum(..counter(heading).at(h.location()))}
  v(5.4pt)
  big([目　录],g:48pt)
  {
    let horiz(l)=h((l - 1)*12pt)
    let h-space(l)=h(l)
    show outline.entry:it=>context {
      let h=it.element;let loc=h.location()
      let target=query(heading-mark).find(q=>q.value==loc)
      let at=if target==none {loc} else {target.location()}
      let ft=if h.level==1 {black} else {face}
      let sz=if h.level==1 {15pt} else {12pt}
      block(width:100%,above:0pt,below:if h.level==1 {7.5pt} else {6pt},plain(link(at,[
        #horiz(h.level)#tx([#pre(h)#if h.numbering!=none {h-space(10pt)}#h.body],z:sz,f:ft,b:h.level==2)
        #box(width:1fr,repeat(".",gap:1.1pt))#tx(str(calc.max(1,folio(at))),z:12pt,f:arial)
      ])))
    }
    outline(title:none,depth:3)
  }
  pg()
  set page(margin:(left:72pt,right:56.7pt,top:72pt,bottom:72pt),background:furniture(72pt,466.55pt))
  tag(none,body-mark)
  let ch=counter("mba-zjgsu-chapter")
  let fig=counter(figure.where(kind:image))
  let tbl=counter(figure.where(kind:table))
  let eq=counter(math.equation)
  let by-ch(n)=[#ch.get().at(0,default:1)-#n]
  set heading(numbering:hnum)
  let level-style=(16pt,15pt,14pt,12pt,12pt,12pt)
  show heading:it=>{
    if it.body==[独创性声明和论文使用授权声明] {return tag(it.location(),heading-mark)}
    let lev=it.level
    if lev==1 {
      if it.numbering!=none {
        context {if counter(heading).at(it.location()).at(0,default:1) > 1 {pg()};v(24.1pt)}
        ch.step();fig.update(0);tbl.update(0);eq.update(0)
      }
    }
    let inner=[#tag(it.location(),heading-mark)#pre(it)#if it.numbering!=none {h(12pt)}#it.body]
    let sz=level-style.at(calc.min(lev - 1,5))
    block(width:100%,above:if lev==2 {31.2pt} else if lev==1 {20.6pt} else {11.4pt},
      below:if lev==2 {17.2pt} else if lev==1 {20.6pt} else {11.4pt},sticky:true,
      if lev <= 2 {align(center,plain(tx(inner,z:sz,f:black,b:lev==1)))}
      else {pad(left:24pt,plain(tx(inner,z:sz,f:black,b:lev>=4)))})
  }
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],numbering:by-ch)
  show figure.where(kind:table):set figure(supplement:[表],numbering:by-ch)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(6pt))
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set text(font:face,size:10.5pt,top-edge:10.5pt)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  set math.equation(numbering:i=>[（#by-ch(i)）],number-align:right+horizon)
  s("body")
  let terminal(title,key)=context {
    let item=s(key)
    if has(item) {
      pg()
      set page(margin:(left:90pt,right:if key=="conclusion" {73.3pt} else {90pt},top:72pt,bottom:72pt),background:furniture(90pt,if key=="conclusion" {431.97pt} else {415.25pt}))
      heading(level:1,numbering:none,title);item
    }
  }
  terminal([结束语],"conclusion")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    pg()
    set page(margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),background:furniture(90pt,415.25pt))
    heading(level:1,numbering:none)[参考文献]
    {
      set text(size:10.5pt,top-edge:10.5pt,font:face)
      set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
      render-bib(s("bibliography"))
    }
  }
  if has(s("appendix")) {
    pg();set page(margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),background:furniture(90pt,415.25pt));heading(level:1,numbering:none)[附录]
    let item=s("appendix");let all=if item.has("children"){item.children}else{(item,)}
    let roots=all.enumerate().filter(((i,e))=>e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1).map(x=>x.first())
    let emit(xs,prefix)={
      fig.update(0);tbl.update(0);eq.update(0);let n(i)=prefix+"-"+str(i)
      show figure.where(kind:image):set figure(numbering:n);show figure.where(kind:table):set figure(numbering:n);set math.equation(numbering:i=>[（#n(i)）])
      for e in xs{if e.func()==heading {labelled-heading(e,heading(level:calc.max(2,e.at("depth",default:2)),numbering:none,e.body))}else{e}}
    }
    if roots.len()==0{emit(all,"A")}else{
      let intro=all.slice(0,roots.first())
      for (i,k) in roots.enumerate(){if i>0{pg()};let prefix=numbering("A",i+1)
        if i==0 and intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
        labelled-heading(all.at(k),heading(level:2,numbering:none,[附录 #prefix #all.at(k).body]));let xs=all.slice(k+1,roots.at(i+1,default:all.len()))
        emit(if i==0{intro+xs}else{xs},prefix)
      }
    }
  }
  if not blind {
    terminal([致谢],"acknowledgements")
    pg()
    set page(margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),background:furniture(90pt,415.25pt))
    heading(level:1,numbering:none)[独创性声明和论文使用授权声明]
    v(50pt)
    big([独 创 性 声 明],g:24pt,z:16pt)
    [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含本人为获得浙江工商大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
    v(14pt)
    blockline([学位论文作者签名：#h(60pt)导师签名：])
    v(8pt)
    blockline([签字日期：　年　月　日#h(32pt)签字日期：　年　月　日])
    v(37pt)
    big([关于论文使用授权的说明],g:19pt,z:16pt)
    [本学位论文作者完全了解浙江工商大学有关保留、使用学位论文的规定：浙江工商大学有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅，可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并且本人电子文档的内容和纸质论文的内容相一致。]
    block(above:0pt,below:6pt,[本论文提交□即日起/□半年/□一年以后，同意发布。])
    block(above:0pt,below:6pt,[“内部”学位论文在解密后也遵守此规定。])
    v(14pt)
    blockline([学位论文作者签名：#h(60pt)导师签名：])
    v(8pt)
    blockline([签字日期：　年　月　日#h(32pt)签字日期：　年　月　日])
    let ai=m("ai_statement",default:"unset")
    if ai in ("used","unused") {
      pg()
      set page(margin:(left:84pt,right:79pt,top:69pt,bottom:72pt),background:furniture(84pt,432.25pt))
      v(7.55pt)
      let disclosure=if ai=="used" {[研究生学位论文（实践成果报告）使用人工智能工具声明]} else {[研究生学位论文（实践成果报告）未使用人工智能工具声明]}
      heading(level:1,numbering:none,disclosure)
      v(13.4pt)
      set par(first-line-indent:(amount:27pt,all:true),leading:21.05pt,spacing:21.05pt)
      if ai=="used" {
        [本学位论文（实践成果报告）的研究与撰写过程，使用了生成式人工智能辅助工具。现按照要求披露如下：]
        block(above:0pt,below:21.05pt,pad(left:27pt,text("1. 使用的生成式人工智能工具名称及目的")))
        block(above:0pt,below:21.05pt,pad(left:27pt,[工具名称：#m("ai_tools")]))
        block(above:0pt,below:21.05pt,pad(left:27pt,[具体用途：#m("ai_purpose")]))
        block(above:0pt,below:21.05pt,pad(left:27pt,text("2. 使用边界与责任说明")))
        [本学位论文（实践成果报告）的核心观点、研究设计、实验方案、论证过程均由本人独立完成；人工智能生成内容均经过本人人工审核、修改与验证，并对其内容负责。本人对论文全部内容的原创性、真实性、学术规范性承担全部责任，不存在由人工智能代写、伪造等学术不端行为。]
        block(above:0pt,below:21.05pt,pad(left:27pt,text("3. 承诺")))
        [本人承诺人工智能工具在学位论文（实践成果报告）中的使用符合国家相关法律法规及学校具体细则要求，不存在不当使用行为，愿意接受审查与监督，并独立承担相应责任和后果。]
      } else {
        [本学位论文（实践成果报告）的研究与撰写过程未使用任何生成式人工智能工具（指能够根据提示自动生成文本、代码、图表等内容的大模型及其衍生工具）。]
        block(above:0pt,below:6pt,[所有内容均基于个人研究、文献阅读及实验数据完成，本人承诺符合学术诚信要求，论文中不存在任何人工智能辅助生成内容。违反本声明所产生的责任与后果，由本人独立承担。])
      }
      v(19pt)
      blockline(align(right,[作者签名：#h(55.8pt)]))
      v(12pt)
      blockline(align(right,[年　　月　　日#h(40pt)]))
    }
  }
}
